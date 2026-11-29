"""Merge a batch of written newspapers into assets/data/newspapers.json (user request: "報紙會是串接劇情
的主要物件 ... 我們請gpt幫忙撰寫 ... 不用一次到位，我們可以分章節慢慢地完整故事").

Each batch comes back from the prompt in docs/NEWS_PROMPT.md as a JSON array. This checks every record
against the prompt's rules - its stretch of years, medium and picture kind from the lists, the lengths the
page has room for, a comma in a subheading after 1500, no "渡石" before 2038 (the year the word is
coined), an id and an order no other record has - prints what's wrong, and only merges a batch with
nothing wrong. Records after 2025 are marked as the ferry stone's years ("story"). The file is written
back in its own layout, oldest first.

  python3 tools/merge_news_batch.py BATCH.json [--dry]

Then draw the new pages: bpyenv/bin/python tools/make_newspaper_assets.py -- ... only=ID,ID
(see that tool), and update docs/NEWS_LEDGER.md.
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data", "newspapers.json")
STRETCHES = ["7A", "7B", "7C", "8A", "8B", "8C", "9A", "9B", "9C", "10A", "10B", "10C",
             "11A", "11B", "11C", "12A", "12B", "12C"]
MEDIUMS = ["泥板", "石碑", "竹簡", "紙莎草", "羊皮紙", "邸報", "手抄新聞信", "報紙", "傳單", "手抄"]
PIC_TYPES = ["城市街景", "建築落成", "廢墟", "農田收成", "市集人群", "港口船隻", "航海探險", "戰後原野", "條約簽署",
             "儀式祭典", "石碑祭壇", "礦坑", "實驗室", "工廠", "機器發明", "交通工具", "天象", "自然災害", "醫院藥房",
             "書與學者", "地圖", "龍的遠影", "發光礦石", "時間異常", "動物", "河湖與魚", "夜景燈火", "通訊", "太空", "空無一人"]
THREADS = ["history", "stone", "dragon", "anomaly", "water", "daily"]
STORY_FROM = 2025
HEAD = ["id", "chapter", "order", "year_label", "date", "medium", "paper", "issue", "story", "real"]


def chars(s):
    return len(re.sub(r"\s", "", s))


def problems(e, ids, orders):
    out = []
    for k in ("id", "chapter", "order", "date", "medium", "paper", "headline", "sub", "body"):
        if k not in e:
            out.append("沒有 %s" % k)
    if out:
        return out
    if e["id"] in ids:
        out.append("id 重複")
    if float(e["order"]) in orders:
        out.append("順序值 %s 和別則相同" % e["order"])
    if e["chapter"] not in STRETCHES:
        out.append("時段 %s 不在表上" % e["chapter"])
    if e["medium"] not in MEDIUMS:
        out.append("載體 %s 不在清單上" % e["medium"])
    if "scene" not in e and e.get("pic_type") not in PIC_TYPES:
        out.append("插圖類型 %s 不在清單上" % e.get("pic_type"))
    if chars(e["headline"]) > 14:
        out.append("主標題 %d 字" % chars(e["headline"]))
    if not 12 <= chars(e["sub"]) <= 32:
        out.append("副標題 %d 字" % chars(e["sub"]))
    if len(e["body"]) != 2 or any(not 25 <= chars(p) <= 80 for p in e["body"]):
        out.append("內文 %s 字" % [chars(p) for p in e["body"]])
    if any(chars(m) > 13 for m in e.get("more", [])):
        out.append("小新聞太長")
    if float(e["order"]) >= 1500 and "，" not in e["sub"]:
        out.append("1500 年以後的副標題沒有逗號")
    text = e["headline"] + e["sub"] + "".join(e["body"]) + "".join(e.get("more", []))
    if float(e["order"]) < 2038 and "渡石" in text:
        out.append("2038 年以前出現「渡石」")
    if any(t not in THREADS for t in e.get("threads", [])):
        out.append("線索主題不在清單上")
    return out


def layout(eds):
    rows = []
    for e in eds:
        r = "  {" + ", ".join('"%s": %s' % (k, json.dumps(e[k], ensure_ascii=False)) for k in HEAD if k in e) + ",\n"
        r += '   "headline": %s, "sub": %s,\n' % (json.dumps(e["headline"], ensure_ascii=False), json.dumps(e["sub"], ensure_ascii=False))
        r += '   "body": %s,\n' % json.dumps(e["body"], ensure_ascii=False)
        if "more" in e:
            r += '   "more": %s,\n' % json.dumps(e["more"], ensure_ascii=False)
        r += "   " + ", ".join('"%s": %s' % (k, json.dumps(e[k], ensure_ascii=False))
                               for k in ["scene", "pic_type", "pic", "age", "rough", "hand"] if k in e)
        extra = [k for k in ["threads", "reveal", "clue"] if k in e]
        if extra:
            r += ",\n   " + ", ".join('"%s": %s' % (k, json.dumps(e[k], ensure_ascii=False)) for k in extra)
        rows.append(r + "}")
    return "[\n" + ",\n".join(rows) + "\n]\n"


def main():
    batch = json.load(open(sys.argv[1]))
    cur = json.load(open(DATA))
    ids = {e["id"] for e in cur}
    orders = {float(e["order"]) for e in cur}
    bad = 0
    for e in batch:
        p = problems(e, ids, orders)
        ids.add(e.get("id"))
        orders.add(float(e.get("order", 0)))
        if p:
            bad += 1
            print("✗", e.get("id"), "；".join(p))
        else:
            print("✓", e["id"], e["year_label"] if "year_label" in e else e["order"], e["headline"])
        if float(e.get("order", 0)) > STORY_FROM:
            e["story"] = True
    if bad:
        print("%d 則有問題，沒有併入" % bad)
        sys.exit(1)
    if "--dry" in sys.argv:
        return
    allx = sorted(cur + batch, key=lambda e: float(e["order"]))
    open(DATA, "w").write(layout(allx))
    print("併入 %d 則，共 %d 則" % (len(batch), len(allx)))


main()
