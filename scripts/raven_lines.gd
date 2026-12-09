class_name RavenLines
extends RefCounted

## User request (12/9: "烏鴉的台詞可以豐富一些，現實中烏鴉很愛叫，我們就把它設計成很聒噪的角色，使用三種方式交換報紙都會
## 有各自說詞(可以三種各自有5~10種說詞，給出指令我請GPT幫忙)，平常單只是靠近也可以觸發他說話(內容可以天花亂墜，設計20種)"):
## everything the crow (Raven) says, kept here on its own so the user's GPT-written lines can be pasted over these -
## the brief for them is docs/RAVEN_LINES_PROMPT.md. They're the user's GPT batch now (12/9; our first drafts before
## that), in its voice: a bragging, gossiping, haggling collector of shiny things whose kind picked through the old
## ones' rubbish long ago.
##   CHATTER  over its head when the traveller comes near (Raven.CHAT_RANGE), one after another while they stay
##   HELLO    the trade window's opening (RavenTrade)
##   FISH, BONE, GOLD   its word once a trade's made, by what it was paid with
##   SNUB     over its head when the window's closed with nothing traded
## (The word 人類 isn't the crow's: the travellers meet that word only in chapter 7 - docs/MAIN_STORY_OUTLINE.md §4 -
## and the crow is about from 2-2; to it they're 大傢伙們. The lines over its head are short - a speech bubble's - and
## a line from one list isn't said again until the rest of that list has been.)

const CHATTER := [
	"嘎！別看我小，我的名氣可大了！",
	"月亮那麼圓，肯定是誰忘了咬一口。",
	"青蛙穿得那麼體面，還不是沒有羽毛！",
	"鱷魚先生泡在水裡，莫非在醃自己？",
	"老龜走得太慢，連影子都想先回家。",
	"龍最怕我了！我躲起來是給牠面子。",
	"我撿過一把湯匙，肯定是給螞蟻划船的。",
	"我祖先住過屋頂，算起來也是名門望族！",
	"狐狸那條尾巴，借來掃巢肯定好用。",
	"這風真沒禮貌，把我的羽毛吹亂了！",
	"狼叫得那麼難聽，居然還敢唱歌。",
	"嘎！小鬼也想偷我的收藏？想得美！",
	"水鬼整天泡水，腳底肯定都皺了。",
	"我有一顆金鈕扣，戴上就像國王！",
	"眼鏡嘛，就是給眼睛穿的小窗戶。",
	"鑰匙有那麼多牙齒，怎麼不會咬魚？",
	"渡石亮歸亮，還是我的羽毛比較漂亮。",
	"嘎！我的巢太小，裝不下我的才華。",
	"大傢伙們的瓶蓋，八成是迷你鍋蓋！",
	"我剛剛想到個發財妙計！咦，忘了。",
]

const HELLO := [
	"嘎！瞧瞧這張舊紙，我可是連睡覺都捨不得壓皺它！",
	"來來來，魚、魚骨、金幣，總有一樣是你捨得的吧？",
	"這可是我的珍藏！至於為什麼珍貴，光看我的表情就知道！",
	"別光盯著我的羽毛呀！今天要交換的是這份舊紀錄。",
	"嘎嘎！一手交貨，一翅交紙，做生意就得這麼乾脆！",
	"我本來想留著自己欣賞的，唉，誰叫我這麼熱心呢！",
	"紙雖然舊了，我的眼光可是一流的！拿點好東西來吧。",
	"大傢伙們留下的寶貝，可不是每隻烏鴉都捨得拿來換！",
]

const FISH := [
	"嘎！這魚肥得漂亮！舊紙歸你，晚餐歸我！",
	"聞聞這股魚腥味！比青蛙攤位上的香味好聞多了。",
	"這魚鱗真亮！差點害我忘了自己是來做生意的。",
	"嘎嘎！釣得不錯嘛！當然，還是我比較會挑魚。",
	"還算像樣！我嘴角上揚只是因為風太大，你別多想。",
	"這條魚沉甸甸的！連我走路都比平常有氣勢了。",
	"我原本沒那麼餓的，都是這條魚先勾引我的！",
	"好魚！好魚！值得我親自替你喊兩聲嘎嘎！",
	"舊紙拿好！我可不想一邊吃魚，一邊替你撿紙。",
	"嘎！謝啦！要不是我長了嘴，這條魚還真捨不得吃。",
]

const BONE := [
	"嘎！從魚頭到魚尾都在，這才叫一副好骨頭！",
	"完整就好，大小不重要！我的巢又不是魚骨比武場。",
	"這副骨頭擺在巢裡，鄰居肯定以為我很有品味！",
	"嘎嘎！有祭壇的味道！跟我平常撿到的可不一樣。",
	"你看這整整齊齊的魚刺！比我梳好的羽毛還整齊。",
	"一根都沒碎！我喜歡這種交貨方式，省得我費心拼湊。",
	"我打算把它擺在巢口，假裝自己是個了不起的漁夫！",
	"這副魚骨真不錯，可惜不能拿來剔牙……我又沒牙！",
	"嘎！我收的是收藏品，可不是吃剩的碎屑。這副正好！",
	"舊紙給你，骨頭給我！你有學問，我有裝飾，公平！",
]

const GOLD := [
	"嘎嘎嘎！五百枚金幣的聲音，比我的歌聲還好聽！",
	"一枚、兩枚、三枚……哎呀，光數著就覺得幸福！",
	"五百金幣！我的巢今天又往豪華鳥窩邁進了一步！",
	"嘎！青蛙那身衣服算什麼？我的金幣才叫閃亮！",
	"我得找個好地方藏起來……你轉過去，不准偷看！",
	"這沉甸甸的感覺！唉，做生意真是甜蜜的負擔。",
	"我可不是貪財，我只是對圓形的亮東西特別有感情！",
	"嘎嘎！我要是再有一對翅膀，就能一邊數錢一邊鼓掌！",
	"舊紙給你！金幣歸我！我就喜歡這種響叮噹的交情。",
	"謝啦！我現在高興得想唱歌，不過還是別委屈你的耳朵。",
]

const SNUB := [
	"嘎！看了半天，原來是來欣賞我的！",
	"不換就不換，我跟舊紙感情可好了！",
	"嘎嘎！嘴巴都講乾了，生意呢？",
	"你走吧！我才沒在偷看你走多遠。",
	"哼，我的寶貝還捨不得離開我呢！",
	"光看不換，真是個有定力的傢伙！",
	"嘎！莫非你被我的美貌迷住了？",
	"沒關係，我對著自己也能聊得很開心！",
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
