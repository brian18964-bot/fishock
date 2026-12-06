"""Which branch each written record is lying in (user request, 12/5: "我打算依照事件的輕重去分散在各地圖，不侷限在
人類系列，自然地圖雖然沒有人類的遺跡，但是仍然是會有人類經過，每張地圖的分支可以設定在不同的國家，這樣可以把事件的發生
報紙遺落"; and 12/6, "開始執行": the 40 core records in the branches the story outline gives them, the other 363
shared out by where they happened). In the game a branch's core records are handed over when a run there gets out
(Campaign.give_core_news); the others are found on its map, in the 文物樹 and under the 文物藤 (Campaign.relics_for_run).

Writes assets/data/news_drops.json, read by scripts/newspapers.gd:
  {"branches": {"2-2": {"core": [ids], "more": [ids]}, ...}, "core_read": {id: [chapters it's understood in]}}

How a record finds its branch:
1. The core 40 (docs/MAIN_STORY_OUTLINE.md section 11): the branch and the chapters it's understood in, as the
   outline's table has them (CORE below).
2. The rest, by where the event happened: the first of PLACES whose words are in the record's paper, headline
   or subheading (then, if none, its body) sends it to one of that rule's branches - the one with the fewest
   records so far. Each branch's country is the outline's section 12.
3. Nothing matched: by its stretch of years (7A..12C) to the human chapter of that age (7..12), again the
   branch with the fewest so far - the human chapters stand in the order of their times.
Chapter 1 and 2-1 get none (the outline: chapter 1 tells nothing of people yet; the first records are found
in 2-2, where picking them up is taught - Campaign.LESSONS "news").

  python3 tools/assign_news_drops.py [--print]
"""
import collections
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data", "newspapers.json")
OUT = os.path.join(ROOT, "assets", "data", "news_drops.json")

# The core 40: id -> (branch it's found in, chapters it's understood in) - docs/MAIN_STORY_OUTLINE.md section 11.
CORE = {
    "11C-23": ("3-2", [6]), "9A-20": ("4-4", [4]), "9B-03": ("5-4", [9]), "9C-20": ("6-1", [6, 9]),
    "11C-21": ("6-3", [6]), "7A-20": ("7-5", [7]), "7B-09": ("2-2", [7]), "7B-20": ("7-3", [7]),
    "7B-01": ("7-2", [7]), "8B-20": ("12-3", [12]), "8C-22": ("8-2", [8]), "8C-20": ("8-5", [8, 11]),
    "8C-23": ("8-5", [8, 10]), "9A-22": ("2-3", [9]), "9B-23": ("2-4", [9]), "10A-23": ("2-2", [9]),
    "n1769": ("9-1", [9]), "n1879": ("10-3", [10]), "10C-01": ("10-4", [10]), "11A-23": ("10-1", [10]),
    "11B-20": ("10-2", [10]), "n1991": ("10-5", [10]), "11C-20": ("10-2", [10]), "n2038": ("11-1", [11]),
    "n2052": ("11-2", [11]), "12B-03": ("11-2", [11]), "n2067": ("11-3", [11]), "12B-02": ("11-1", [11]),
    "12B-21": ("11-3", [11]), "12B-20": ("11-5", [11]), "12B-23c": ("11-5", [11]), "12B-23": ("12-1", [12]),
    "12B-23b": ("12-2", [12]), "12C-21": ("12-5", [12]), "12C-22": ("11-4", [11, 12]), "n2071": ("12-1", [12]),
    "12C-20": ("12-4", [12]), "12A-20": ("12-3", [12]), "12C-20d": ("12-3", [12]), "n_last": ("12-5", [12]),
}

CHINA = ["8-1", "8-2", "8-3", "8-4", "8-5"]
ENGLAND = ["9-1", "9-2", "9-3", "9-4", "9-5"]
JAPAN = ["10-1", "10-2", "10-3", "10-4", "10-5"]
USA = ["11-1", "11-2", "11-3", "11-4", "11-5", "12-1", "12-2", "12-4", "12-5"]
CITY = ["12-1", "12-2", "12-4", "12-5"]
EGYPT = ["7-1", "7-2"]
IRAQ = ["7-5"]
ANCIENT_SEA = ["7-1", "7-3", "7-5"]

# Where each happened (the outline's countries, section 12): [words, branches]. The first rule with a word in
# the record wins; a more particular place stands before the wider one that holds it.
PLACES = [
    # (the south bank: the Lin family's willow by the old altar, 885-2071 - the turtle's home, Fuzhou)
    [["南岸", "林氏", "林家"], ["12-3"]],
    # the natural maps' countries
    [["安那托利亞", "土耳其", "呂底亞", "尼西亞", "君士坦丁堡"], ["2-2"]],
    [["波羅的海", "立陶宛"], ["2-3"]],
    [["巴爾幹", "多瑙河", "布達佩斯", "喀爾巴阡"], ["2-4"]],
    [["挪威", "斯瓦巴", "北極", "北歐"], ["3-1"]],
    [["阿拉斯加", "北方森林"], ["3-2"]],
    [["努納福特", "加拿大", "聖羅倫斯"], ["3-3"]],
    [["冰島", "北大西洋移居"], ["3-4"]],
    [["葡萄牙", "里斯本", "博哈多爾", "卡利卡特", "塞維亞"], ["5-4"]],
    [["馬利", "尼日河", "非洲"], ["4-1"]],
    [["雅斯里布", "麥地那", "阿拉伯"], ["4-2"]],
    [["馬格里布", "撒哈拉", "尼羅河新城", "蘇伊士"], ["4-3"]],
    [["中亞", "西域", "波斯", "草原"], ["4-4"]],
    [["阿曼"], ["4-5"]],
    [["紐西蘭", "南極", "澳洲", "墨爾本", "雪梨"], ["6-4"]],
    [["薩摩亞", "庫克群島", "南太平洋", "太平洋島"], ["5-1"]],
    [["加勒比", "西印度", "海地"], ["5-1", "5-3"]],
    # (the Indus cities are the ancient world's - their age's chapter)
    [["印度河", "哈拉帕"], "ERA"],
    [["斯里蘭卡", "印度", "加爾各答", "模里西斯", "爪哇", "耶輸陀羅補羅", "阿格拉"], ["5-2"]],
    [["巴西", "里約", "南美", "安地斯", "烏拉圭", "蒙特維多"], ["5-3"]],
    # ("德文" alone is the German tongue - 9A-13's German Bible)
    [["普利茅斯", "艾迪斯通", "德文郡"], ["6-1"]],
    [["北海"], ["6-2"]],
    [["愛爾蘭", "大西洋", "布列塔尼"], ["6-3"]],
    # the human world (chapters 7-12, each its age's)
    [["法尤姆", "孟斐斯", "亞歷山卓", "埃及北岸", "薩卡拉", "吉薩"], ["7-1"]],
    [["上埃及", "阿拜多斯", "尼羅河"], ["7-2"]],
    [["埃及"], EGYPT],
    [["上游河灣", "幼發拉底", "兩河上游", "埃卜拉", "烏加里特"], ["7-3"]],
    [["努比亞", "阿克蘇姆", "蘇丹"], ["7-4"]],
    [["兩河", "烏魯克", "蘇美", "烏爾", "拉格什", "阿卡德", "吉爾蘇", "普茲里什達甘", "巴比倫", "尼尼微", "底格里斯",
      "巴格達"], IRAQ],
    [["克里特", "愛琴海", "迦太基", "馬爾他", "奧林匹亞", "奧林匹克", "科林斯", "希臘", "南義大利", "龐貝"], None],
    [["江南溪村", "臨安", "浙"], ["8-2"]],
    [["江南"], ["8-1"]],
    [["徽州", "安徽"], ["8-3"]],
    [["福建", "閩"], ["8-4"]],
    [["江淮", "山河兩村", "汴京", "洛陽"], ["8-5"]],
    [["長安", "神都", "益州", "北京", "大明", "秦郡", "周地", "周王", "宋", "朝鮮", "漢城"], CHINA],
    [["科茲窩", "英格蘭中部"], ["9-1"]],
    [["約克"], ["9-2"]],
    [["諾森布里亞", "蘭開夏", "英格蘭北部"], ["9-3"]],
    [["蘇格蘭", "格拉斯哥"], ["9-4"]],
    [["威爾斯"], ["9-5"]],
    [["倫敦", "英格蘭", "牛津", "西敏寺", "格林威治", "不列顛"], ENGLAND],
    [["岐阜"], ["10-1"]],
    [["京都", "平安京", "近江", "比叡", "大阪"], ["10-2"]],
    [["和歌山"], ["10-3"]],
    [["北山", "東北"], ["10-4"]],
    [["九州"], ["10-5"]],
    [["日本", "東京", "橫濱", "飛鳥", "平城京"], JAPAN],
    # the modern papers that name no country (the outline: chapters 11 and 12 are the United States)
    [["紐約", "第六區"], ["12-4"]],
    [["療養院", "東岸"], ["12-2"]],
    [["北岸城市", "臨時通報"], ["12-1"]],
    [["南方漁港", "南方港灣", "港區", "河口"], ["12-5"]],
    [["北部河谷"], ["11-3"]],
    [["北部山村", "西部山區", "牲畜", "國家公園"], ["11-4"]],
    [["中部河谷", "南部河岸"], ["11-5"]],
    [["北岸", "南部住宅"], CITY],
    [["波士頓", "費城", "春田", "芝加哥", "奧克拉荷馬", "舊金山", "北美", "美國"], USA],
    # (the rest of Europe after the Romans: the European village is the nearest - chapter 9's)
    [["羅馬", "威尼斯", "巴黎", "法蘭西", "德意志", "荷蘭", "阿姆斯特丹", "義大利", "比薩", "佛羅倫斯", "科隆", "沙特爾",
      "沃姆斯", "美因茲", "紐倫堡", "維滕貝格", "巴塞爾", "安特衛普", "魯汶", "雷根斯堡", "聖迪耶", "日內瓦", "阿爾卑斯",
      "維爾茨堡", "布爾諾", "巴勒摩", "拉文納", "柏林", "北義", "法國", "英國", "德國", "歐洲"], None],
]

# A few that name no place but whose place is known (the anchors' words are a child's, without names).
OVERRIDE = {
    "n1825": ["9-3"],      # the first public railway: Stockton and Darlington, the north of England
    "n1844": USA,          # the first telegram: Washington to Baltimore
    "n1903": USA,          # the first powered flight: the dunes of Kitty Hawk
    "n1918": ENGLAND,      # the Great War's end: the Western Front
    "10C-05": ["4-5"],     # the coelacanth (East London, South Africa): with the underground spring's ancient fish
    "11C-03": ["5-2"],     # India's lander (its "南極" is the moon's)
}
# Who gets none (see the module's note).
NONE = {"1-1", "1-2", "1-3", "1-4", "1-5", "2-1"}
ALL = (["2-2", "2-3", "2-4", "3-1", "3-2", "3-3", "3-4", "4-1", "4-2", "4-3", "4-4", "4-5", "5-1", "5-2", "5-3", "5-4",
        "6-1", "6-2", "6-3", "6-4", "7-1", "7-2", "7-3", "7-4", "7-5"] + CHINA + ENGLAND + JAPAN
       + ["11-1", "11-2", "11-3", "11-4", "11-5", "12-1", "12-2", "12-3", "12-4", "12-5"])


def era_branches(rec):
    ch = int(rec["chapter"][:-1])
    # (12-3, the south bank, keeps to its own line: the Lin family's and the old altar's)
    return [b for b in ALL if int(b.split("-")[0]) == ch and b != "12-3"]


def rule_for(text, rec):
    for words, branches in PLACES:
        if any(w in text for w in words):
            if branches == "ERA":
                return era_branches(rec)
            if branches is None:
                # Europe beyond the branches' countries: the ancient world's (before the 8th stretch) to the
                # ancient sea's shores, after it to the European village.
                return ANCIENT_SEA if rec["chapter"].startswith("7") else ENGLAND
            return branches
    return None


def assign(records):
    load = collections.Counter()
    out = {b: {"core": [], "more": []} for b in ALL}
    how = {}
    for rec in records:
        if rec["id"] in CORE:
            b = CORE[rec["id"]][0]
            out[b]["core"].append(rec["id"])
            load[b] += 1
            how[rec["id"]] = (b, "core")
    for rec in sorted(records, key=lambda r: float(r["order"])):
        if rec["id"] in CORE:
            continue
        head = rec["paper"] + rec["headline"] + rec.get("sub", "")
        branches = OVERRIDE.get(rec["id"])
        why = "override"
        if branches is None:
            branches = rule_for(head, rec)
            why = "place"
        if branches is None:
            branches = rule_for("".join(rec.get("body", [])), rec)
            why = "body"
        if branches is None:
            branches = era_branches(rec)
            why = "era"
        b = min(branches, key=lambda x: (load[x], branches.index(x)))
        out[b]["more"].append(rec["id"])
        load[b] += 1
        how[rec["id"]] = (b, why)
    return out, how


def main():
    records = json.load(open(DATA, encoding="utf-8"))
    ids = {r["id"] for r in records}
    missing = [i for i in CORE if i not in ids]
    if missing:
        sys.exit("core records not in the data: %s" % missing)
    out, how = assign(records)
    assert not any(b in NONE for b in out)
    assert sum(len(v["core"]) + len(v["more"]) for v in out.values()) == len(records)
    data = {"branches": out, "core_read": {i: CORE[i][1] for i in CORE}}
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
        f.write("\n")
    counts = {b: len(v["core"]) + len(v["more"]) for b, v in out.items()}
    print("wrote %s: %d records over %d branches (fewest %d, most %d)" % (
        os.path.relpath(OUT, ROOT), len(records), len(out), min(counts.values()), max(counts.values())))
    if "--print" in sys.argv:
        by = {r["id"]: r for r in records}
        for b in ALL:
            print("%-5s %2d  %s" % (b, counts[b], "  ".join(
                "%s[%s]%s" % (i, how[i][1][0], by[i]["headline"]) for i in out[b]["core"] + out[b]["more"])))


if __name__ == "__main__":
    main()
