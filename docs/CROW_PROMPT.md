# 烏鴉角色：生成 T 字姿勢圖的指令

（12/9，使用者：「我要製作烏鴉角色……烏鴉會是進入遊戲後隨機出現的角色，用來取代文物樹，文物出現在樹中不好解釋，
但是有隻聰明的烏鴉會在人類時期就經常翻垃圾找食物的動物來說，他習慣去收集人類文物比較解釋的通」「給我生成 T pose 的圖的指令，我拿去生成 3D 模組並綁骨架」）

流程：用下面的指令生成圖 → Meshy 圖轉 3D（有正、側、背三張就用多圖） → Mixamo 自動綁骨架。
交回來的檔案跟老龜、青蛙一樣：Meshy 帶貼圖的 FBX（zip），加上 Mixamo 任一動作、選 **With Skin** 下載的 FBX
（FBX Binary、30 fps、Keyframe Reduction: none）。我們再用自己的工具轉成遊戲資產（原始檔不進版控）。

## 中文指令（給 GPT 等能畫圖的模型，整段複製）

```
請幫我畫一張遊戲角色設定圖，這張圖會直接拿去「圖片轉 3D 模型」，再自動綁骨架做動畫，所以姿勢和構圖的要求很嚴格，請全部照做。

一、角色是誰
- 一隻很聰明的烏鴉，用兩隻腳站立、像人一樣穿衣服的擬人動物。
- 背景：很久以前人類消失了，之後動物慢慢有了智慧。牠的祖先在人類時代就常在街角翻垃圾找吃的，所以牠從小習慣撿人類留下的東西：舊報紙、竹簡、泥板碎片、鑰匙、瓶蓋、停掉的懷錶。現在牠是個到處收集人類遺物的收藏家，有點驕傲、愛炫耀，但很懂這些東西。
- 個性要從造型看得出來：精明、好奇、有點神氣，不是邪惡或陰森的烏鴉。

二、造型
- 羽毛：全身黑色，帶一點藍紫色光澤；喙中長、閉著；眼睛明亮有神，直視前方。
- 頭身比例接近真實的成年人（頭約占身高六分之一），身形偏瘦長，不要 Q 版大頭。
- 手臂：是覆蓋羽毛的翅膀形手臂，末端是能抓東西的手，四根細長、彼此分開的手指（指尖像羽毛末端）。手臂上的羽毛短而服貼，不能往下垂到身體旁邊。
- 腳：兩條腿，大腿到膝蓋有蓬鬆羽毛，小腿是鱗片，腳掌平貼地面，三根腳趾朝前、一根朝後，腳趾稍微張開。可以不穿鞋。
- 尾巴：短短一束尾羽在身後，不碰地、不夾在兩腿之間。
- 服裝（貼身、拼補過的舊人類布料，顏色低飽和：芥末黃、橄欖綠、鐵鏽紅、舊皮革棕，不要用紫色）：
  - 一件到腰的短背心或短夾克，很多小口袋，有補丁；下襬不超過臀部。
  - 斜背一個貼身的舊帆布包在腰側，包口露出捲起的舊報紙和一小捆竹簡（貼著包，不要垂出來晃）。
  - 胸前口袋扣著一個舊懷錶，指針停在三點十七分（錶鏈短、貼著背心）。
  - 鼻樑（喙根）上架一副細金屬圓框眼鏡，一邊鏡片有裂痕。
- 美術風格：和我們已經做好的「老龜長者」「青蛙紳士」同一系列——介於寫實和繪本之間的風格化 3D 角色，像高品質動畫電影裡的擬人動物；材質有手工感（羽毛、布料、皮革、木頭、金屬都看得出質地）；整體大地色、低飽和，像會出現在夜晚營火邊故事書裡的角色。

三、姿勢（最重要，請一定照做）
- 標準 T 字姿勢：站直，雙臂往左右水平伸直（可以略往下 10～20 度），手肘伸直，掌心朝下，手指伸直、稍微張開。
- 雙腳伸直，與肩同寬，腳尖朝前，兩腳完全分開、不交叉。
- 頭和身體都正對鏡頭，表情自然、喙閉著。
- 手臂和身體之間、兩腿之間都要看得到明顯的空隙，沒有任何東西連在一起。
- 雙手空著，不拿任何東西。

四、構圖
- 只有這一個角色，全身完整入鏡（頭頂到腳底都不能被切掉），角色置中，四周留一點空白。
- 正面、正交視角（沒有透視變形），鏡頭在胸口高度。
- 純白或淺灰的乾淨背景，柔和均勻的打光，不要強烈陰影、不要地面倒影、不要投影。
- 不要文字、標誌、浮水印、邊框。

五、不能畫的（會讓 3D 模型或綁骨架失敗）
- 披風、長大衣下襬、裙子、長圍巾、垂下的布條或流蘇。
- 展開的大翅膀，或從手臂垂到身體旁邊的長羽毛。
- 懸空晃動的小飾品、長鏈子、手裡或背上拿的道具（手杖、燈、書本等）。
- 坐姿、彎腰、動作姿勢、斜角或俯仰視角。
- 半透明、發光、煙霧、粒子效果。

六、交稿
- 先交一張正面 T 字姿勢全身圖。
- 我確認後，請用完全相同的角色、服裝、姿勢、背景和光線，再畫側面（朝右）和背面各一張，三張要能對得起來。
```

## 英文版（給 Meshy 的文字轉圖或其他只吃英文的工具）

```
Full-body character design of an anthropomorphic clever crow, standing upright like a person, for image-to-3D and auto-rigging.
Glossy black feathers with a faint blue-violet sheen, closed medium-length beak, bright alert eyes looking straight ahead,
slim adult proportions (head about 1/6 of height, not chibi). Feathered wing-arms ending in grasping hands with four long,
clearly separated slender fingers; arm feathers short and tight, nothing hanging below the arms. Two legs with fluffy feathered
thighs and scaly shins, feet flat on the ground, three toes forward and one back. Short tail feathers behind, off the ground.
Outfit made of patched, worn human fabrics in muted mustard, olive, rust and old leather brown: a waist-length vest with many
small pockets, a snug canvas satchel at the hip with a rolled old newspaper and a small bundle of bamboo slips tucked in, an old
pocket watch on a short chain clipped to the vest with its hands stopped at 3:17, thin round wire-rim glasses with one cracked lens.
A scavenger-collector of human relics: shrewd, curious, a little proud, not sinister.
Strict T-pose: standing straight, arms straight out to the sides (horizontal or up to 15 degrees down), elbows straight, palms down,
fingers straight and slightly spread, legs straight and shoulder-width apart, toes forward, clear gaps under the arms and between
the legs, hands empty. Front view, orthographic, camera at chest height, whole body in frame and centered, plain white background,
soft even lighting, no harsh shadows, no floor reflection.
Stylized 3D animated-film look between realistic and storybook, handcrafted materials, earthy low-saturation palette, matching
a series with an old turtle sage and a dapper frog gentleman.
No cape, no long coat tails, no skirt, no long scarf, no dangling straps or trinkets, no spread wings, no long feathers hanging from
the arms, no props in hand, no text, no watermark, single character only.
```
