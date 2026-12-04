"""The newspapers (user request: "報紙是要讓玩家可以知道這個世界發生了什麼事情，貼圖也要隨著講述的事件有所變化，
可以把人類有報紙之後，幾次重大的事件 ... 去把人類的歷史進程簡單地連接起來，最後因為各地出現了渡石 ... 導致人類文明漸漸
失去，野生動物們確因此獲得了智慧"; and the story as the user settled it - "渡石依照故事去做，他是一種礦石，後期被
人類發掘使用，所以各地才會有對應的渡石可以傳送 ... 報紙也一起修正", docs/WORLD.md) - made our own from the folded
newspaper the user gave (Newspaper.fbx). Its
model and its picture are never committed; only what this makes (user request: "使用前都要透過我們自己的修正，
變成我們的資產").

What's ours:
  - the paper: the user's folded sheet's outline (its slight skew) drawn finer, crumpled a little, one
    corner lifted, folded round at the middle - the front page's upper half on top, its lower half
    underneath, both sides printed (a double-sided material); lying on the ground (its underside at 0),
    its middle over the origin;
  - every edition's front page drawn here (assets/data/newspapers.json - the real history from the first
    weekly in 1605 to the web, the glowing ore turning up in its corners; then the ferry stone's years:
    time kept in the stone, the stones joining every town, time borrowed from tomorrow, the notice when
    time went wrong, and the last day's words, copied out by hand): its masthead, date and number,
    headline, the story, the columns round it, and - on the few picked for one (see pictured: the turning
    points drawn by hand, a handful of the written ones) - a picture of the event, the rest words only set
    larger; and how it's printed changes with the times: a line engraving until 1900, a halftone photograph after, a coloured
    masthead once papers had them, a handbill when time went wrong, and a pencil sketch on the last,
    hand-copied one; the paper yellows and stains with age;
  - the records from before newspapers, each on what its age wrote on ("medium": a clay tablet, a stele,
    bamboo slips, papyrus, parchment, a court gazette, a handwritten newsletter) - and the editions
    written in batches (docs/NEWS_PROMPT.md), the few with a picture pictured by their kind ("pic_type")
    as their era would look, with what their description names added; the clay, stone and bamboo ones lie on a slab of
    our own instead of the folded paper.

  bpyenv/bin/python tools/make_newspaper_assets.py -- news=Newspaper.fbx out=assets/models/news \\
      pages=assets/ui/news [sheet=OUT.png] [pages_too=0] [only=ID,ID]

writes OUT/newspaper.glb and OUT/slab.glb (the tablet the clay, stone and bamboo records lie on - each
with a first page on it, small: the game puts each edition's page on its model), PAGES/<id>.jpg (each
edition's front page - pages_too=0 leaves them as they are and makes only the models; only= makes just
those pages, no models) and OUT/newspaper.json (the sizes, m). Fonts: Noto Serif TC
(OFL, a variable font - the type) and LXGW WenKai TC (OFL - the handwriting), from FONT_CACHE (default
/tmp/fishock-fonts).
"""
import json
import math
import os
import re
import sys

import bpy
import bmesh  # (only there once bpy is)
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARGS = dict(a.split("=", 1) for a in sys.argv[sys.argv.index("--") + 1:])
FONTS = os.environ.get("FONT_CACHE", "/tmp/fishock-fonts")
SERIF = os.path.join(FONTS, "NotoSerifTC.ttf")
KAI = os.path.join(FONTS, "LXGWWenKaiTC-Regular.ttf")
KAI_BOLD = os.path.join(FONTS, "LXGWWenKaiTC-Bold.ttf")
LATIN = os.path.join(ROOT, "assets", "fonts", "Philosopher-Latin.ttf")
EDITIONS = sorted(json.load(open(os.path.join(ROOT, "assets", "data", "newspapers.json"))), key=lambda e: e["order"])

# (a page, px - drawn at twice that and shrunk; the page's size, m: a broadsheet, folded once)
PAGE = (896, 1184)
SS = 2
SHEET = (0.5, 0.66)
# (a clay tablet's, a stone's, a bundle of bamboo slips' slab, m: across, long, thick - the game thins it for
# bamboo and thickens it for stone)
SLAB = (0.22, 0.29, 0.03)
GAP = 0.003
CURL = 0.03
CRUMPLE = 0.004
# (how each era prints its picture: until when)
ENGRAVED_UNTIL = 1900


def serif(px, weight=400):
    f = ImageFont.truetype(SERIF, max(6, int(px)))
    f.set_variation_by_axes([weight])
    return f


def kai(px, bold=False):
    return ImageFont.truetype(KAI_BOLD if bold else KAI, max(6, int(px)))


def noise(w, h, rng, scale, octaves=3):
    out = np.zeros((h, w), np.float32)
    amp, total = 1.0, 0.0
    for o in range(octaves):
        cells = max(2, int(scale * (2 ** o)))
        g = rng.random((cells + 1, cells + 1)).astype(np.float32)
        out += np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC), np.float32) / 255.0 * amp
        total += amp
        amp *= 0.5
    return out / total


def fit(text, make, max_w, max_px, min_px=10):
    px = max_px
    while px > min_px:
        f = make(px)
        if f.getlength(text) <= max_w:
            return f
        px -= 2
    return make(min_px)


def largest(make, fits, hi, lo, step=4):
    """The largest font make(px), from hi down to lo, that fits(font) - a page with no picture sets its words
    as large as its room allows (see pictured)."""
    px = hi
    while px > lo and not fits(make(px)):
        px -= step
    return make(max(px, lo))


def para_h(paras, f, width, lead, gap=0.0, indent="　　"):
    """How tall `paras` stand in font f across `width`, each line f.size * lead and `gap` after each."""
    return sum(len(wrap(indent + p, f, width)) * f.size * lead + gap for p in paras)


def wrap(text, f, width):
    """`text` broken into lines no wider than `width` (Chinese: anywhere, but not before punctuation)."""
    lines, line = [], ""
    for ch in text:
        if f.getlength(line + ch) > width and line and ch not in "，。、；：？！」』）…":
            lines.append(line)
            line = ch
        else:
            line += ch
    if line:
        lines.append(line)
    return lines


# ------------------------------------------------------------------ the pictures: grey scenes

class Scene:
    """A grey picture (L: 0 black .. 255 white) drawn in fractions of its width and height."""

    def __init__(self, w, h, sky):
        self.w, self.h = w, h
        self.img = Image.new("L", (w, h), sky)
        self.d = ImageDraw.Draw(self.img)

    def P(self, fx, fy):
        return (fx * self.w, fy * self.h)

    def poly(self, pts, fill, outline=None, width=1):
        self.d.polygon([self.P(*p) for p in pts], fill=fill, outline=outline, width=int(width * self.h / 400))

    def rect(self, x0, y0, x1, y1, fill, outline=None, width=1):
        self.d.rectangle([self.P(x0, y0), self.P(x1, y1)], fill=fill, outline=outline, width=int(width * self.h / 400))

    def disc(self, fx, fy, r, fill, outline=None, width=1):
        x, y = self.P(fx, fy)
        rr = r * self.h
        self.d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=fill, outline=outline, width=int(width * self.h / 400))

    def oval(self, fx, fy, rx, ry, fill, outline=None, width=1):
        x, y = self.P(fx, fy)
        self.d.ellipse([x - rx * self.h, y - ry * self.h, x + rx * self.h, y + ry * self.h], fill=fill, outline=outline,
                       width=int(width * self.h / 400))

    def line(self, pts, fill, width=1):
        self.d.line([self.P(*p) for p in pts], fill=fill, width=max(1, int(width * self.h / 400)), joint="curve")

    def gradient(self, y0, y1, top, bottom):
        a, b = int(y0 * self.h), int(y1 * self.h)
        for y in range(a, b):
            t = (y - a) / max(1, b - a)
            self.d.line([(0, y), (self.w, y)], fill=int(top + (bottom - top) * t))

    def glow(self, fx, fy, r, peak):
        """A soft light round (fx, fy), r (of the height)."""
        a = np.asarray(self.img, np.float32)
        yy, xx = np.mgrid[0:self.h, 0:self.w].astype(np.float32)
        x, y = self.P(fx, fy)
        k = np.clip(1.0 - np.hypot(xx - x, yy - y) / (r * self.h), 0, 1) ** 2
        a = a + (peak - a) * k
        self.img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
        self.d = ImageDraw.Draw(self.img)

    def person(self, fx, fy, hgt, fill, hat=None, arm=None):
        """A small figure standing at (fx, fy) (its feet), hgt tall (of the height)."""
        hw = hgt / self.w * self.h
        self.disc(fx, fy - hgt * 0.88, hgt * 0.1, fill)
        self.poly([(fx - hw * 0.16, fy - hgt * 0.76), (fx + hw * 0.16, fy - hgt * 0.76), (fx + hw * 0.2, fy - hgt * 0.36),
                   (fx - hw * 0.2, fy - hgt * 0.36)], fill)
        self.line([(fx - hw * 0.08, fy - hgt * 0.38), (fx - hw * 0.12, fy)], fill, 3)
        self.line([(fx + hw * 0.08, fy - hgt * 0.38), (fx + hw * 0.12, fy)], fill, 3)
        if hat == "top":
            self.rect(fx - hw * 0.08, fy - hgt * 1.1, fx + hw * 0.08, fy - hgt * 0.96, fill)
            self.rect(fx - hw * 0.14, fy - hgt * 0.97, fx + hw * 0.14, fy - hgt * 0.95, fill)
        if arm:
            self.line([(fx, fy - hgt * 0.7), arm], fill, 3)

    def bird(self, fx, fy, s, fill, ang=0.0):
        c, sn = math.cos(ang), math.sin(ang)
        pts = [(-1.0, -0.4), (-0.4, 0.0), (0.0, 0.15), (0.4, 0.0), (1.0, -0.4)]
        k = s * self.h / self.w
        self.line([(fx + (x * c - y * sn) * k, fy + (x * sn + y * c) * s) for x, y in pts], fill, 2)

    def cloud(self, fx, fy, s, fill, rng):
        for _ in range(6):
            self.oval(fx + (rng.random() - 0.5) * s * self.h / self.w * 1.6, fy + (rng.random() - 0.5) * s * 0.5,
                      s * (0.3 + rng.random() * 0.3), s * (0.22 + rng.random() * 0.2), fill)


def sc_press(s, rng):
    s.gradient(0, 0.84, 210, 196)
    s.rect(0, 0.84, 1, 1, 160)
    s.rect(0.04, 0.12, 0.18, 0.5, 245, 60, 3)
    s.line([(0.11, 0.12), (0.11, 0.5)], 60, 3)
    s.line([(0.04, 0.31), (0.18, 0.31)], 60, 3)
    for x in (0.3, 0.58):
        s.rect(x, 0.06, x + 0.04, 0.9, 85, 20, 2)
    s.rect(0.26, 0.04, 0.66, 0.13, 70, 20, 2)
    s.rect(0.3, 0.3, 0.62, 0.36, 95, 20, 2)
    s.rect(0.445, 0.36, 0.475, 0.5, 55)
    for k in range(6):
        y = 0.37 + k * 0.022
        s.line([(0.445, y), (0.475, y + 0.012)], 200, 1)
    s.line([(0.46, 0.44), (0.7, 0.4)], 40, 7)
    s.rect(0.37, 0.5, 0.55, 0.55, 110, 20, 2)
    s.rect(0.26, 0.6, 0.66, 0.67, 95, 20, 2)
    s.rect(0.36, 0.58, 0.56, 0.6, 245, 40, 1)
    for x in (0.28, 0.62):
        s.rect(x, 0.67, x + 0.025, 0.9, 80)
    s.person(0.76, 0.9, 0.62, 55, arm=(0.7, 0.4))
    s.line([(0.66, 0.1), (0.99, 0.14)], 50, 2)
    for k in range(4):
        x = 0.69 + k * 0.075
        s.rect(x, 0.105 + k * 0.005, x + 0.05, 0.27 + k * 0.005, 248, 70, 1)
    for x in (0.12, 0.17):
        s.disc(x, 0.72, 0.035, 70)
        s.line([(x, 0.75), (x, 0.84)], 70, 4)


def sc_steam(s, rng):
    s.gradient(0, 0.8, 226, 206)
    for k in range(5):
        x = 0.62 + k * 0.08
        s.rect(x, 0.45 - (k % 2) * 0.08, x + 0.07, 0.8, 150)
        s.rect(x + 0.02, 0.12 + (k % 3) * 0.05, x + 0.035, 0.45, 140)
        s.cloud(x + 0.03, 0.08 + (k % 3) * 0.05, 0.07, 185, rng)
    s.rect(0, 0.8, 1, 1, 175)
    s.rect(0.06, 0.36, 0.34, 0.82, 130, 30, 2)
    for r in range(10):
        y = 0.38 + r * 0.044
        s.line([(0.06, y), (0.34, y)], 105, 1)
    s.rect(0.36, 0.0, 0.4, 0.4, 110, 30, 2)
    s.cloud(0.39, 0.04, 0.12, 200, rng)
    s.rect(0.14, 0.44, 0.2, 0.82, 70, 20, 2)
    s.rect(0.31, 0.26, 0.35, 0.82, 90, 20, 2)
    s.line([(0.1, 0.3), (0.62, 0.21)], 45, 12)
    s.disc(0.33, 0.255, 0.03, 30)
    s.line([(0.17, 0.29), (0.17, 0.44)], 50, 6)
    s.disc(0.62, 0.56, 0.27, None, 35, 14)
    s.disc(0.62, 0.56, 0.05, 40)
    for k in range(8):
        a = k * math.pi / 4
        s.line([(0.62, 0.56), (0.62 + math.cos(a) * 0.27 * s.h / s.w, 0.56 + math.sin(a) * 0.27)], 50, 5)
    s.line([(0.62, 0.21), (0.62 + 0.1 * s.h / s.w, 0.46)], 45, 6)
    s.cloud(0.12, 0.42, 0.06, 235, rng)


def sc_bastille(s, rng):
    s.gradient(0, 0.85, 232, 210)
    for k in range(5):
        s.cloud(0.25 + k * 0.14, 0.1 + (k % 2) * 0.06, 0.1, 170 + k * 6, rng)
    s.rect(0.18, 0.32, 0.82, 0.86, 140, 40, 2)
    for x in (0.16, 0.37, 0.58, 0.79):
        s.rect(x, 0.22, x + 0.07, 0.86, 120, 35, 2)
        for k in range(4):
            s.rect(x + k * 0.019, 0.18, x + k * 0.019 + 0.011, 0.22, 120)
        for y in (0.35, 0.55):
            s.rect(x + 0.03, y, x + 0.04, y + 0.06, 30)
    for k in range(3):
        s.cloud(0.4 + k * 0.03, 0.16 - k * 0.05, 0.05 + k * 0.02, 120 + k * 25, rng)
    s.rect(0, 0.84, 1, 1, 170)
    for row in range(3):
        for k in range(40):
            x = k / 39.0 + (rng.random() - 0.5) * 0.02
            y = 0.86 + row * 0.055
            s.disc(x, y, 0.03, 45 + row * 10)
            s.oval(x, y + 0.06, 0.03, 0.04, 45 + row * 10)
            if rng.random() < 0.18:
                s.line([(x, y), (x + 0.01, y - 0.25)], 35, 2)
                if rng.random() < 0.6:
                    s.rect(x + 0.01, y - 0.25, x + 0.05, y - 0.2, 235, 35, 1)


def sc_train(s, rng):
    s.gradient(0, 0.7, 230, 214)
    s.poly([(0, 0.62), (0.2, 0.5), (0.45, 0.58), (0.7, 0.46), (1, 0.56), (1, 0.8), (0, 0.8)], 200)
    s.rect(0, 0.8, 1, 1, 180)
    s.line([(0, 0.9), (1, 0.9)], 40, 4)
    s.line([(0, 0.95), (1, 0.95)], 40, 4)
    for k in range(30):
        x = k / 29.0
        s.line([(x, 0.88), (x - 0.01, 0.97)], 90, 4)
    for k in range(6):
        s.cloud(0.4 + k * 0.1, 0.25 - k * 0.025, 0.07 + k * 0.012, 205 + k * 4, rng)
    s.rect(0.3, 0.52, 0.55, 0.74, 70, 20, 2)
    for x in (0.36, 0.42, 0.48):
        s.line([(x, 0.52), (x, 0.74)], 120, 2)
    s.poly([(0.32, 0.52), (0.36, 0.52), (0.37, 0.3), (0.31, 0.3)], 55, 20, 2)
    s.rect(0.3, 0.27, 0.38, 0.31, 40)
    s.rect(0.55, 0.4, 0.66, 0.8, 90, 20, 2)
    s.rect(0.575, 0.45, 0.635, 0.56, 215)
    s.disc(0.47, 0.8, 0.11, 60, 15, 3)
    s.disc(0.37, 0.84, 0.07, 60, 15, 3)
    s.line([(0.37, 0.84), (0.47, 0.8)], 30, 4)
    for x0 in (0.68, 0.86):
        s.rect(x0, 0.5, x0 + 0.16, 0.82, 125, 30, 2)
        for k in range(3):
            s.rect(x0 + 0.015 + k * 0.05, 0.55, x0 + 0.045 + k * 0.05, 0.64, 220)
            s.disc(x0 + 0.03 + k * 0.05, 0.61, 0.02, 60)
        s.disc(x0 + 0.04, 0.85, 0.04, 60)
        s.disc(x0 + 0.12, 0.85, 0.04, 60)
    for k in range(5):
        s.person(0.03 + k * 0.045, 0.86, 0.26, 55, hat="top" if k % 2 == 0 else None)


def sc_telegraph(s, rng):
    s.gradient(0, 0.78, 232, 214)
    s.rect(0, 0.78, 1, 1, 185)
    poles = [(0.48, 0.12, 0.8), (0.64, 0.26, 0.74), (0.76, 0.36, 0.7), (0.85, 0.43, 0.67), (0.92, 0.48, 0.65), (0.97, 0.51, 0.64)]
    for x, top, foot in poles:
        s.line([(x, top), (x, foot)], 60, 5 * (foot - top) + 1)
        s.line([(x - 0.03 * (foot - top), top + 0.03), (x + 0.03 * (foot - top), top + 0.03)], 60, 3)
    for w in (-1, 1):
        for i in range(len(poles) - 1):
            x0, t0, f0 = poles[i]
            x1, t1, f1 = poles[i + 1]
            a = (x0 + w * 0.03 * (f0 - t0), t0 + 0.03)
            b = (x1 + w * 0.03 * (f1 - t1), t1 + 0.03)
            pts = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + math.sin(math.pi * t) * 0.03 * (f0 - t0)) for t in np.linspace(0, 1, 12)]
            s.line(pts, 50, 2)
    for k, mark in enumerate("· — · · —"):
        if mark != " ":
            x = 0.53 + k * 0.022
            if mark == "·":
                s.disc(x, 0.08, 0.008, 40)
            else:
                s.line([(x - 0.008, 0.08), (x + 0.008, 0.08)], 40, 3)
    s.rect(0.03, 0.72, 0.42, 0.78, 105, 30, 2)
    s.rect(0.08, 0.64, 0.3, 0.72, 80, 20, 2)
    s.line([(0.1, 0.62), (0.32, 0.6)], 40, 6)
    s.disc(0.33, 0.6, 0.03, 50)
    s.line([(0.19, 0.62), (0.19, 0.66)], 40, 4)
    pts = [(0.3 + t * 0.12, 0.64 - math.sin(t * 9) * 0.02 - t * 0.2) for t in np.linspace(0, 1, 30)]
    s.line(pts, 240, 10)
    s.line(pts, 60, 1)


def sc_bulb(s, rng):
    s.gradient(0, 1, 70, 40)
    s.glow(0.5, 0.42, 0.75, 248)
    for k in range(16):
        a = k * math.tau / 16
        r0, r1 = 0.4, 0.55
        s.line([(0.5 + math.cos(a) * r0 * s.h / s.w, 0.42 + math.sin(a) * r0), (0.5 + math.cos(a) * r1 * s.h / s.w, 0.42 + math.sin(a) * r1)], 255, 2)
    s.disc(0.5, 0.4, 0.3, 252, 60, 3)
    s.poly([(0.46, 0.66), (0.54, 0.66), (0.535, 0.72), (0.465, 0.72)], 230, 60, 2)
    s.rect(0.465, 0.72, 0.535, 0.86, 100, 30, 2)
    for k in range(5):
        y = 0.735 + k * 0.025
        s.line([(0.465, y), (0.535, y + 0.012)], 50, 2)
    s.line([(0.48, 0.66), (0.48, 0.42), (0.52, 0.42), (0.52, 0.66)], 90, 2)
    pts = [(0.48 + 0.04 * t, 0.42 - math.sin(t * math.pi) * 0.1) for t in np.linspace(0, 1, 14)]
    s.line(pts, 20, 3)
    s.poly([(0, 1), (0, 0.84), (0.06, 0.84), (0.06, 0.76), (0.12, 0.76), (0.12, 0.88), (0.2, 0.88), (0.2, 0.8), (0.3, 0.8), (0.3, 1)], 30)
    s.poly([(0.7, 1), (0.7, 0.82), (0.78, 0.82), (0.78, 0.74), (0.86, 0.74), (0.86, 0.86), (1, 0.86), (1, 1)], 30)
    for k in range(4):
        s.disc(0.33 + k * 0.035, 0.93, 0.035, 25)
        s.disc(0.6 + k * 0.035, 0.94, 0.035, 25)


def sc_plane(s, rng):
    s.gradient(0, 0.62, 236, 214)
    s.rect(0.6, 0.55, 1, 0.62, 175)
    for k in range(8):
        x = 0.62 + k * 0.05
        s.line([(x, 0.58), (x + 0.02, 0.575)], 140, 2)
    s.poly([(0, 0.64), (0.25, 0.56), (0.55, 0.6), (0.8, 0.58), (1, 0.62), (1, 1), (0, 1)], 205)
    s.poly([(0, 0.82), (0.3, 0.72), (0.6, 0.8), (1, 0.74), (1, 1), (0, 1)], 188)
    s.line([(0.08, 0.86), (0.42, 0.78)], 80, 4)
    s.oval(0.55, 0.84, 0.18, 0.03, 165)
    s.rect(0.32, 0.29, 0.7, 0.31, 70, 25, 1)
    s.rect(0.32, 0.4, 0.7, 0.42, 70, 25, 1)
    for x in (0.36, 0.44, 0.58, 0.66):
        s.line([(x, 0.31), (x, 0.4)], 50, 2)
        s.line([(x, 0.31), (x + 0.08, 0.4)], 120, 1)
    s.rect(0.2, 0.33, 0.27, 0.35, 80)
    s.line([(0.27, 0.34), (0.32, 0.36)], 60, 2)
    s.rect(0.76, 0.3, 0.79, 0.42, 80)
    s.line([(0.7, 0.36), (0.76, 0.36)], 60, 2)
    s.oval(0.47, 0.39, 0.05, 0.012, 40)
    for x in (0.54, 0.57):
        s.oval(x, 0.36, 0.006, 0.05, 90)
    s.person(0.38, 0.84, 0.18, 55)
    s.bird(0.1, 0.2, 0.03, 90)
    s.bird(0.16, 0.16, 0.025, 90)


def sc_dove(s, rng):
    s.gradient(0, 0.72, 232, 210)
    s.disc(0.5, 0.72, 0.24, 248)
    for k in range(13):
        a = math.pi + k * math.pi / 12
        s.line([(0.5 + math.cos(a) * 0.28 * s.h / s.w, 0.72 + math.sin(a) * 0.28), (0.5 + math.cos(a) * 0.42 * s.h / s.w, 0.72 + math.sin(a) * 0.42)], 250, 3)
    s.rect(0, 0.72, 1, 1, 150)
    s.poly([(0, 0.78), (1, 0.76), (1, 0.8), (0, 0.82)], 110)
    for k in range(9):
        x = 0.04 + k * 0.12
        s.line([(x - 0.012, 0.66), (x + 0.012, 0.8)], 40, 3)
        s.line([(x + 0.012, 0.66), (x - 0.012, 0.8)], 40, 3)
    pts = [(t, 0.7 + (0.02 if int(t * 60) % 2 else -0.02)) for t in np.linspace(0, 1, 61)]
    s.line(pts, 40, 1)
    s.oval(0.47, 0.34, 0.09, 0.04, 245, 40, 2)
    s.disc(0.54, 0.31, 0.03, 245, 40, 2)
    s.poly([(0.565, 0.31), (0.585, 0.315), (0.565, 0.32)], 60)
    s.poly([(0.44, 0.32), (0.3, 0.1), (0.36, 0.1), (0.5, 0.31)], 240, 40, 2)
    s.poly([(0.46, 0.33), (0.62, 0.08), (0.66, 0.12), (0.52, 0.33)], 235, 40, 2)
    for k in range(4):
        s.line([(0.36 + k * 0.03, 0.12 + k * 0.04), (0.42 + k * 0.02, 0.12 + k * 0.05)], 120, 1)
    s.poly([(0.4, 0.33), (0.33, 0.37), (0.36, 0.3)], 240, 40, 2)
    s.line([(0.585, 0.315), (0.66, 0.34)], 60, 2)
    for k in range(4):
        x = 0.6 + k * 0.018
        s.oval(x, 0.33 + (k % 2) * 0.02 - 0.01, 0.012, 0.006, 80)


def sc_rebuild(s, rng):
    s.gradient(0, 0.8, 222, 204)
    s.cloud(0.3, 0.12, 0.12, 196, rng)
    s.poly([(0.02, 0.86), (0.02, 0.3), (0.08, 0.22), (0.12, 0.34), (0.18, 0.26), (0.22, 0.4), (0.26, 0.86)], 130, 40, 2)
    for x, y in [(0.06, 0.42), (0.15, 0.45), (0.06, 0.62), (0.15, 0.64)]:
        s.rect(x, y, x + 0.05, y + 0.1, 210)
    s.poly([(0.3, 0.86), (0.3, 0.5), (0.36, 0.44), (0.42, 0.56), (0.46, 0.86)], 140, 40, 2)
    s.rect(0, 0.82, 1, 1, 160)
    for k in range(18):
        s.poly([(k * 0.06, 0.86), (k * 0.06 + 0.03, 0.8 - rng.random() * 0.04), (k * 0.06 + 0.07, 0.86)], 120 + int(rng.random() * 40))
    s.rect(0.6, 0.48, 0.86, 0.84, 110, 30, 2)
    for r in range(9):
        y = 0.48 + r * 0.04
        s.line([(0.6, y), (0.86, y)], 70, 1)
        off = 0.02 if r % 2 else 0.0
        for c in range(7):
            x = 0.6 + off + c * 0.04
            if x < 0.86:
                s.line([(x, y), (x, y + 0.04)], 70, 1)
    for x in (0.58, 0.88):
        s.line([(x, 0.3), (x, 0.84)], 60, 3)
    s.line([(0.58, 0.4), (0.88, 0.4)], 60, 3)
    s.line([(0.58, 0.3), (0.88, 0.3)], 60, 3)
    s.person(0.5, 0.86, 0.34, 55, arm=(0.55, 0.62))
    s.person(0.94, 0.86, 0.34, 55, arm=(0.88, 0.55))
    s.person(0.73, 0.4, 0.24, 55, arm=(0.78, 0.36))
    s.line([(0.36, 0.95), (0.36, 0.82)], 70, 3)
    for k in range(4):
        sgn = 1 if k % 2 else -1
        s.oval(0.36 + sgn * 0.012, 0.92 - k * 0.025, 0.02, 0.008, 80)


def sc_satellite(s, rng):
    s.img.paste(35, (0, 0, s.w, s.h))
    for _ in range(140):
        s.disc(rng.random(), rng.random() * 0.7, 0.002 + rng.random() * 0.004, 200 + int(rng.random() * 55))
    s.disc(0.5, 2.6, 2.0, 130)
    s.disc(0.5, 2.62, 1.98, 110)
    for _ in range(14):
        s.oval(rng.random(), 0.72 + rng.random() * 0.28, 0.05 + rng.random() * 0.12, 0.012 + rng.random() * 0.02, 175)
    s.glow(0.42, 0.38, 0.6, 70)
    for k, (dx, dy) in enumerate([(-0.3, 0.1), (-0.26, 0.2), (-0.32, -0.05), (-0.22, -0.12)]):
        s.line([(0.42, 0.38), (0.42 + dx, 0.38 + dy + 0.25)], 215, 2)
    s.disc(0.42, 0.38, 0.11, 160, 220, 2)
    s.disc(0.405, 0.36, 0.075, 205)
    s.disc(0.395, 0.345, 0.035, 240)
    for k in range(3):
        r = 0.16 + k * 0.06
        x, y = s.P(0.42, 0.38)
        rr = r * s.h
        s.d.arc([x - rr, y - rr, x + rr, y + rr], -50, 10, fill=210, width=3)


def sc_moon(s, rng):
    s.img.paste(15, (0, 0, s.w, s.h))
    for _ in range(60):
        s.disc(rng.random(), rng.random() * 0.45, 0.002 + rng.random() * 0.003, 160 + int(rng.random() * 60))
    s.disc(0.8, 0.22, 0.12, 170)
    s.disc(0.83, 0.2, 0.11, 15)
    s.oval(0.78, 0.22, 0.04, 0.02, 210)
    s.poly([(0, 0.58), (0.3, 0.5), (0.6, 0.56), (1, 0.48), (1, 1), (0, 1)], 165)
    for _ in range(16):
        x, y, r = rng.random(), 0.55 + rng.random() * 0.45, 0.02 + rng.random() * 0.06
        s.oval(x, y, r, r * 0.35, 135)
        s.oval(x, y + r * 0.06, r * 0.85, r * 0.26, 185)
    s.line([(0.14, 0.62), (0.14, 0.32)], 220, 3)
    s.rect(0.14, 0.32, 0.24, 0.39, 235, 120, 1)
    for k in range(3):
        s.line([(0.14, 0.345 + k * 0.016), (0.24, 0.345 + k * 0.016)], 140, 1)
    s.poly([(0.32, 0.92), (0.34, 0.66), (0.4, 0.6), (0.46, 0.64), (0.47, 0.8), (0.44, 0.98), (0.36, 0.99)], 110)
    for k in range(10):
        y = 0.65 + k * 0.032
        s.line([(0.345, y), (0.455, y - 0.01)], 70 if k % 2 else 150, 4)


def sc_web(s, rng):
    s.gradient(0, 0.82, 222, 206)
    s.rect(0, 0.82, 1, 1, 150)
    nodes = [(0.08 + rng.random() * 0.18, 0.1 + rng.random() * 0.7) for _ in range(6)] + \
            [(0.72 + rng.random() * 0.24, 0.1 + rng.random() * 0.7) for _ in range(7)]
    for i, a in enumerate(nodes):
        for b in nodes[i + 1:]:
            if math.hypot(a[0] - b[0], (a[1] - b[1]) * s.h / s.w) < 0.18 or rng.random() < 0.06:
                s.line([a, b], 110, 2)
    for x, y in nodes:
        s.disc(x, y, 0.025, 60)
        s.line([(x, y), (0.46, 0.4)], 175, 1)
    s.rect(0.3, 0.12, 0.62, 0.74, 175, 40, 3)
    s.rect(0.34, 0.18, 0.58, 0.6, 50)
    s.disc(0.46, 0.39, 0.17, 120, 210, 2)
    for k in (-0.1, 0, 0.1):
        s.oval(0.46 + k * 0.3, 0.39, 0.17 * (1 - abs(k) * 4), 0.17, None, 200, 1)
    s.line([(0.46 - 0.17 * s.h / s.w, 0.39), (0.46 + 0.17 * s.h / s.w, 0.39)], 200, 1)
    s.rect(0.42, 0.74, 0.5, 0.8, 140)
    s.poly([(0.28, 0.9), (0.64, 0.9), (0.6, 0.82), (0.32, 0.82)], 160, 40, 2)
    for r in range(3):
        for c in range(14):
            x = 0.33 + c * 0.021 - r * 0.004
            s.rect(x, 0.835 + r * 0.02, x + 0.015, 0.85 + r * 0.02, 110)
    f = ImageFont.truetype(LATIN, int(s.h * 0.05))
    s.d.text(s.P(0.43, 0.62), "WWW", font=f, fill=230)


def _clock(s, fx, fy, r, hour, minute, face=238, ink=50):
    """A clock face at (fx, fy), r (of the height), its hands at hour:minute."""
    s.disc(fx, fy, r, face, ink, 2)
    k = s.h / s.w
    for t in range(12):
        a = t * math.tau / 12
        s.line([(fx + math.cos(a) * r * 0.8 * k, fy + math.sin(a) * r * 0.8), (fx + math.cos(a) * r * 0.92 * k, fy + math.sin(a) * r * 0.92)], ink, 2)
    for turn, ln, wd in (((hour % 12 + minute / 60.0) / 12.0, 0.5, 4), (minute / 60.0, 0.78, 2)):
        a = turn * math.tau - math.pi / 2
        s.line([(fx, fy), (fx + math.cos(a) * r * ln * k, fy + math.sin(a) * r * ln)], ink, wd)


def sc_vault(s, rng):
    s.gradient(0, 0.8, 214, 200)
    s.rect(0, 0.8, 1, 1, 168)
    for k in range(3):
        y = 0.22 + k * 0.2
        s.rect(0.03, y, 0.24, y + 0.015, 110)
        for j in range(4):
            x = 0.045 + j * 0.05
            s.rect(x, y - 0.1, x + 0.03, y, 225, 80, 1)
    _clock(s, 0.32, 0.16, 0.08, 10, 8)
    s.rect(0.44, 0.62, 0.56, 0.86, 120, 40, 2)
    s.glow(0.5, 0.45, 0.42, 250)
    s.oval(0.5, 0.3, 0.13, 0.1, None, 90, 2)
    s.line([(0.5 - 0.13 * s.h / s.w, 0.3), (0.5 - 0.13 * s.h / s.w, 0.62)], 90, 2)
    s.line([(0.5 + 0.13 * s.h / s.w, 0.3), (0.5 + 0.13 * s.h / s.w, 0.62)], 90, 2)
    s.line([(0.44, 0.62), (0.56, 0.62)], 90, 2)
    s.poly([(0.47, 0.6), (0.475, 0.44), (0.49, 0.38), (0.5, 0.46), (0.51, 0.34), (0.525, 0.45), (0.535, 0.6)], 70, 30, 2)
    s.line([(0.505, 0.4), (0.505, 0.58)], 200, 1)
    for x, fresh in ((0.6, True), (0.66, False)):
        s.rect(x - 0.012, 0.72, x + 0.012, 0.8, 140, 50, 1)
        if fresh:
            s.line([(x, 0.72), (x, 0.6)], 60, 2)
            for t in range(5):
                a = t * math.tau / 5
                s.oval(x + math.cos(a) * 0.012, 0.58 + math.sin(a) * 0.02, 0.012, 0.012, 240, 60, 1)
        else:
            s.line([(x, 0.72), (x + 0.005, 0.64), (x + 0.025, 0.66)], 60, 2)
            s.oval(x + 0.03, 0.68, 0.012, 0.016, 120)
    s.person(0.78, 0.9, 0.5, 60, arm=(0.72, 0.62))
    s.rect(0.72, 0.6, 0.745, 0.66, 235, 60, 1)
    s.person(0.88, 0.9, 0.48, 70)


def sc_network(s, rng):
    s.gradient(0, 0.72, 228, 210)
    x = 0.0
    while x < 1.0:
        w = 0.04 + rng.random() * 0.05
        s.rect(x, 0.45 - rng.random() * 0.2, x + w, 0.72, 172)
        x += w + 0.01
    s.rect(0, 0.72, 1, 1, 188)
    for k in range(9):
        s.line([(0.42, 0.72), (-0.4 + k * 0.25, 1.0)], 160, 1)
    s.line([(0, 0.82), (1, 0.82)], 165, 1)
    s.line([(0, 0.92), (1, 0.92)], 165, 1)
    s.glow(0.41, 0.45, 0.5, 248)
    for k in range(3):
        s.oval(0.41, 0.45, 0.16 + k * 0.07, 0.34 + k * 0.07, None, 225 - k * 10, 2)
    s.poly([(0.37, 0.8), (0.365, 0.3), (0.39, 0.14), (0.44, 0.12), (0.455, 0.3), (0.45, 0.8)], 85, 30, 2)
    for k in range(4):
        y = 0.32 + k * 0.11
        s.line([(0.38, y), (0.41, y - 0.03), (0.44, y)], 40, 2)
    for k in range(7):
        t = k / 6.0
        x = 0.5 + t * 0.42
        hgt = 0.2 + t * 0.2
        s.person(x, 0.8 + t * 0.14, hgt, 60 if k else 175)
    s.rect(0.62, 0.06, 0.96, 0.42, 236, 60, 2)
    for (fx, fy, rx, ry) in [(0.69, 0.2, 0.06, 0.07), (0.76, 0.3, 0.04, 0.06), (0.84, 0.17, 0.08, 0.06), (0.9, 0.31, 0.04, 0.04)]:
        s.oval(fx, fy, rx, ry, 170)
    dots = [(0.68, 0.17), (0.76, 0.3), (0.82, 0.15), (0.87, 0.2), (0.9, 0.32), (0.7, 0.24)]
    for i, a in enumerate(dots):
        for b in dots[i + 1:]:
            if rng.random() < 0.55:
                mid = ((a[0] + b[0]) / 2, min(a[1], b[1]) - 0.05)
                s.line([a, mid, b], 70, 1)
    for d in dots:
        s.disc(d[0], d[1], 0.012, 40)


def sc_borrow(s, rng):
    s.gradient(0, 0.75, 230, 210)
    x = 0.0
    while x < 1.0:
        w = 0.05 + rng.random() * 0.06
        top = 0.35 + rng.random() * 0.3
        built = rng.random() < 0.6
        if built:
            s.rect(x, top, x + w, 0.88, 130 + int(rng.random() * 30), 60, 1)
        else:
            for k in range(6):
                y = top + k * (0.88 - top) / 6
                s.line([(x, y), (x + w, y)], 90, 1)
            s.line([(x, top), (x, 0.88)], 90, 1)
            s.line([(x + w, top), (x + w, 0.88)], 90, 1)
            s.line([(x + w * 0.5, top - 0.18), (x + w * 0.5, 0.88)], 70, 2)
            s.line([(x - 0.04, top - 0.16), (x + w + 0.06, top - 0.16)], 70, 2)
        x += w + 0.008
    s.rect(0, 0.88, 1, 1, 160)
    _clock(s, 0.5, 0.36, 0.26, 7, 40, 240, 40)
    k = s.h / s.w
    for j in range(4):
        r = 0.3 + j * 0.035
        x0, y0 = s.P(0.5, 0.36)
        rr = r * s.h
        s.d.arc([x0 - rr, y0 - rr, x0 + rr, y0 + rr], 200 - j * 30, 300 - j * 30, fill=80, width=3)
    a = math.radians(200)
    tipx, tipy = 0.5 + math.cos(a) * 0.3 * k, 0.36 + math.sin(a) * 0.3
    s.poly([(tipx, tipy), (tipx + 0.02, tipy - 0.04), (tipx + 0.025, tipy + 0.02)], 80)
    for i in range(30):
        s.disc(0.02 + i * 0.033, 0.95 + (i % 2) * 0.02, 0.028, 70)


def sc_anomaly(s, rng):
    s.gradient(0, 0.82, 196, 160)
    s.rect(0, 0.82, 1, 1, 145)
    s.poly([(0.62, 0.82), (0.62, 0.4), (0.68, 0.4), (0.68, 0.3), (0.72, 0.24), (0.76, 0.3), (0.76, 0.4), (0.84, 0.4), (0.84, 0.3),
            (0.88, 0.24), (0.92, 0.3), (0.92, 0.82)], None, 215, 2)
    for x in (0.6, 0.78, 0.9):
        s.rect(x, 0.55, x + 0.1, 0.84, 120, 50, 2)
        s.poly([(x - 0.01, 0.55), (x + 0.05, 0.47), (x + 0.11, 0.55)], 100, 50, 2)
    s.rect(0.44, 0.12, 0.56, 0.84, 112, 40, 2)
    s.poly([(0.43, 0.12), (0.5, 0.02), (0.57, 0.12)], 90, 40, 2)
    _clock(s, 0.5, 0.26, 0.09, 3, 17, 230, 40)
    s.line([(0.2, 0.84), (0.2, 0.5)], 60, 6)
    for k in range(9):
        a = math.pi + k * math.pi / 8
        s.oval(0.2 + math.cos(a) * 0.08 * (1 if k < 5 else 0.5), 0.42 + math.sin(a) * 0.12, 0.06, 0.05, 80 if k < 5 else 145)
    for k in range(5):
        a = -math.pi / 2 + (k - 2) * 0.4
        s.line([(0.2, 0.5), (0.2 + 0.08 + math.cos(a) * 0.08, 0.36 + math.sin(a) * 0.12)], 60, 2)
    for k in range(10):
        a = k * math.tau / 10
        s.bird(0.5 + math.cos(a) * 0.16, 0.14 + math.sin(a) * 0.06, 0.025, 50, math.sin(a) * 0.5)
    for k in range(4):
        s.person(0.3 + k * 0.03, 0.9, 0.18, 50)


def _ledger_fields(s, rng):
    """The time supply's books, every loan ticked off as done with the day it was to be made good beside it,
    and next to them a farm's log - the same field drawn day after day, not grown at all (the clue)."""
    s.gradient(0, 1, 236, 226)
    s.rect(0.04, 0.06, 0.44, 0.94, 250, 60, 2)
    for j in range(6):
        y = 0.16 + j * 0.12
        s.line([(0.08, y), (0.3, y)], 120, 1.5)
        s.line([(0.33, y - 0.02), (0.35, y + 0.01), (0.4, y - 0.05)], 40, 2.5)
    s.disc(0.3, 0.83, 0.095, None, 70, 3)
    s.d.text(s.P(0.247, 0.785), "完成", font=serif(s.h * 0.08, 900), fill=60)
    f = serif(s.h * 0.055, 700)
    for k in range(6):
        x0, y0 = 0.5 + (k % 3) * 0.155, 0.08 + (k // 3) * 0.44
        s.rect(x0, y0, x0 + 0.14, y0 + 0.38, 252, 70, 1.5)
        s.d.text(s.P(x0 + 0.01, y0 + 0.01), str(k + 1), font=f, fill=60)
        s.line([(x0 + 0.01, y0 + 0.3), (x0 + 0.13, y0 + 0.3)], 90, 1.5)
        for c in range(4):
            cx = x0 + 0.025 + c * 0.03
            s.line([(cx, y0 + 0.3), (cx, y0 + 0.21)], 70, 2)
            s.line([(cx, y0 + 0.24), (cx + 0.012, y0 + 0.2)], 70, 1.5)


def _overlap_scene(s, rng):
    """A street corner of now - the road, a traffic light, poles and their wires running on into the
    ordinary streets - with the wooden station that stood there long ago showing through it, half there,
    and people stopped to look. No portal, no glow: just two times in one street (the clue)."""
    s.gradient(0, 0.62, 222, 206)
    s.rect(0, 0.62, 1, 1, 150)
    s.poly([(0.38, 0.62), (0.62, 0.62), (1.0, 1.0), (0.0, 1.0)], 120)
    for k in range(5):
        y = 0.66 + k * 0.07
        s.line([(0.5, y), (0.5, y + 0.035)], 235, 3)
    _buildings(s, "modern", 0.62, rng, x0=0.66, x1=1.0, tone=135, tall=0.42)
    for x in (0.08, 0.6, 0.92):
        s.line([(x, 0.64), (x, 0.12)], 60, 3)
    s.line([(0.08, 0.16), (0.6, 0.18), (0.92, 0.15), (1.0, 0.16)], 70, 1)
    s.line([(0.0, 0.2), (0.08, 0.2), (0.6, 0.22), (1.0, 0.21)], 70, 1)
    s.line([(0.6, 0.3), (0.52, 0.3)], 60, 3)
    s.rect(0.49, 0.26, 0.53, 0.38, 50)
    for j, v in enumerate((235, 120, 120)):
        s.disc(0.51, 0.285 + j * 0.035, 0.012, v)
    old = Scene(s.w, s.h, 225)
    old.poly([(0.14, 0.62), (0.14, 0.4), (0.3, 0.26), (0.46, 0.4), (0.46, 0.62)], 150, 40, 2)
    old.poly([(0.1, 0.42), (0.3, 0.22), (0.5, 0.42)], 100, 40, 2)
    for k in range(6):
        x = 0.16 + k * 0.05
        old.line([(x, 0.42), (x, 0.62)], 110, 1)
    old.rect(0.26, 0.5, 0.34, 0.62, 70)
    old.rect(0.16, 0.45, 0.22, 0.52, 200, 40, 1)
    old.rect(0.38, 0.45, 0.44, 0.52, 200, 40, 1)
    old.rect(0.0, 0.62, 0.56, 0.66, 130, 40, 1)
    for x in (0.04, 0.2, 0.36, 0.52):
        old.line([(x, 0.66), (x, 0.72)], 80, 2)
    a = np.asarray(s.img, np.float32)
    b = np.asarray(old.img, np.float32)
    m = b != 225
    a[m] = a[m] * 0.45 + b[m] * 0.55
    s.img = Image.fromarray(a.astype(np.uint8))
    s.d = ImageDraw.Draw(s.img)
    for k, x in enumerate((0.62, 0.68, 0.76)):
        s.person(x, 0.94, 0.24, 45, arm=(x - 0.06, 0.74) if k == 1 else None)


def _bridge_photos(s, rng):
    """Two photographs from the same stretch of river bank, stamped with the same time, pinned side by
    side: in one only the bridge of now; in the other an old stone arch bridge stands beside it as plainly
    as any real one, and the water sits higher on the piers and the gauge post (the clue: the two pictures
    don't agree, the river included). No glow, no portal - an ordinary bridge where none should be."""
    s.gradient(0, 1, 182, 160)
    f = serif(s.h * 0.065, 800)
    fn = serif(s.h * 0.04, 800)
    for i, (x0, wl) in enumerate(((0.04, 0.8), (0.52, 0.6))):
        def P(u, v):
            return (x0 + 0.02 + u * 0.4, 0.07 + v * 0.71)

        def R(u0, v0, u1, v1, fill, outline=None, width=1):
            s.rect(*P(u0, v0), *P(u1, v1), fill, outline, width)
        s.rect(x0, 0.04, x0 + 0.44, 0.96, 244, 90, 1)
        R(0, 0, 1, 0.2, 230)
        R(0, 0.2, 1, 0.42, 216)
        for k in range(8):
            u = 0.08 + k * 0.12
            s.oval(*P(u, 0.39), 0.022, 0.026, 140)
        for u, h in ((0.03, 0.1), (0.17, 0.15), (0.6, 0.12), (0.8, 0.17)):
            R(u, 0.42 - h, u + 0.08, 0.42, 165, 110, 1)
        R(0, 0.42, 1, 1, 150)
        for k in range(16):
            v = 0.45 + k * 0.036
            u = (k * 0.37) % 0.7
            s.line([P(u, v), P(u + 0.25, v)], 182, 1)
        # (the bridge of now: a flat deck on slim piers, in both)
        s.line([P(0, 0.1), P(1, 0.1)], 70, 1.5)
        for k in range(21):
            s.line([P(k / 20, 0.1), P(k / 20, 0.14)], 70, 1)
        R(0, 0.14, 1, 0.2, 80)
        for u in (0.2, 0.5, 0.8):
            R(u - 0.022, 0.2, u + 0.022, wl, 100)
            R(u - 0.022, wl, u + 0.022, min(1.0, wl + (wl - 0.2) * 0.35), 128)
            s.oval(*P(u, wl), 0.03, 0.006, 205)
        if i == 1:
            # (the old stone bridge, nearer and lower, as solid and ordinary as the new one)
            R(0, 0.3, 1, 0.34, 176, 60, 1)
            for k in range(25):
                s.line([P(k / 24, 0.3), P(k / 24, 0.34)], 120, 1)
            R(0, 0.34, 1, wl, 186, 60, 1.5)
            for k in range(3):
                v = 0.37 + k * 0.04
                s.line([P(0, v), P(1, v)], 140, 1)
            for c in (0.17, 0.5, 0.83):
                a0, a1 = s.P(*P(c - 0.13, 0.43)), s.P(*P(c + 0.13, 2 * wl - 0.43))
                s.d.pieslice([a0, a1], 180, 360, fill=70)
                s.d.arc([a0, a1], 180, 360, fill=40, width=int(s.h / 200))
                for k in range(9):
                    ang = math.pi + k * math.pi / 8
                    cx, cy = c, wl
                    rx, ry = 0.13, wl - 0.43
                    s.line([P(cx + math.cos(ang) * rx, cy + math.sin(ang) * ry),
                            P(cx + math.cos(ang) * (rx + 0.04), cy + math.sin(ang) * (ry + 0.05))], 120, 1)
            R(0, wl, 1, 0.8, 150)
            for c in (0.17, 0.5, 0.83):
                a0, a1 = s.P(*P(c - 0.12, wl - 0.1)), s.P(*P(c + 0.12, wl + 0.1))
                s.d.pieslice([a0, a1], 0, 180, fill=118)
            for k in range(6):
                v = wl + 0.02 + k * 0.035
                s.line([P(0.05 + (k % 3) * 0.2, v), P(0.3 + (k % 3) * 0.2, v)], 182, 1)
        # (the gauge post in front of it all, its marks numbered: the water stands at a different one)
        R(0.84, 0.24, 0.92, 1.0, 242, 50, 1)
        for k in range(7):
            v = 0.27 + k * 0.1
            R(0.84, v, 0.88 if k % 2 else 0.92, v + 0.02, 40)
            if v + 0.02 < wl:
                s.d.text(s.P(*P(0.935, v - 0.012)), str(7 - k), font=fn, fill=30)
        R(0.84, wl, 0.92, 1.0, 150)
        R(0.84, wl, 0.92, min(1.0, wl + 0.08), 175)
        s.line([P(0.81, wl), P(0.95, wl)], 30, 2)
        s.d.text(s.P(x0 + 0.13, 0.855), "觀測 14:20", font=f, fill=40)
    for x in (0.26, 0.74):
        s.disc(x, 0.04, 0.02, 90, 40, 1)


def _mill_sketches(s, rng):
    """Two field sheets on the same printed form, the same date in the same box, the same hills and the
    same bend of the river drawn on both: one station's has an old wooden water mill and trees in full leaf,
    the other's the embankment of now and trees letting their leaves fall (the clue: careful observers,
    one form, one day - and two worlds). Drawn like ordinary pencil notes, no glow or portal."""
    s.gradient(0, 1, 176, 158)
    lab = serif(s.h * 0.05, 800)
    hand = kai(s.h * 0.06)
    for i, (x0, label) in enumerate(((0.04, "甲站"), (0.53, "乙站"))):
        x1 = x0 + 0.43

        def P(u, v):
            return (x0 + 0.02 + u * 0.39, 0.3 + v * 0.6)
        s.rect(x0, 0.05, x1, 0.95, 247, 110, 1)
        s.rect(x0 + 0.15, 0.03, x0 + 0.28, 0.07, 120, 60, 1)
        s.rect(x0 + 0.02, 0.1, x1 - 0.02, 0.26, None, 120, 1)
        s.line([(x0 + 0.02, 0.18), (x1 - 0.02, 0.18)], 120, 1)
        s.line([(x0 + 0.12, 0.1), (x0 + 0.12, 0.26)], 120, 1)
        s.d.text(s.P(x0 + 0.03, 0.115), "站別", font=lab, fill=70)
        s.d.text(s.P(x0 + 0.03, 0.195), "日期", font=lab, fill=70)
        s.d.text(s.P(x0 + 0.15, 0.105), label, font=hand, fill=40)
        s.d.text(s.P(x0 + 0.15, 0.185), "10 / 14", font=hand, fill=40)
        s.rect(*P(0, 0), *P(1, 1), None, 130, 1)
        s.line([P(0, 0.22), P(0.15, 0.12), P(0.3, 0.18), P(0.48, 0.08), P(0.7, 0.16), P(0.85, 0.1), P(1, 0.17)], 90, 1.5)
        s.line([P(0, 0.42), P(1, 0.4)], 80, 1.5)
        for j in range(6):
            v = 0.5 + j * 0.05
            s.line([P(0.04 + (j % 2) * 0.1, v), P(0.5 + (j % 3) * 0.12, v)], 150, 1)
        s.line([P(0, 0.78), P(1, 0.76)], 70, 1.5)
        trees = (0.68, 0.86)
        if i == 0:
            s.rect(*P(0.12, 0.2), *P(0.42, 0.44), 236, 60, 1.5)
            s.poly([P(0.08, 0.2), P(0.27, 0.06), P(0.46, 0.2)], 225, 60, 1.5)
            for j in range(6):
                u = 0.14 + j * 0.05
                s.line([P(u, 0.21), P(u, 0.43)], 150, 1)
            s.rect(*P(0.24, 0.32), *P(0.3, 0.44), 120, 60, 1)
            cx, cy = P(0.5, 0.46)
            r = 0.13 * 0.6
            s.disc(cx, cy, r, None, 50, 1.5)
            s.disc(cx, cy, r * 0.2, None, 50, 1)
            for j in range(8):
                a = j * math.tau / 8
                k = s.h / s.w
                s.line([(cx, cy), (cx + math.cos(a) * r * k, cy + math.sin(a) * r)], 70, 1)
                s.line([(cx + math.cos(a) * r * k, cy + math.sin(a) * r),
                        (cx + math.cos(a) * r * 1.25 * k, cy + math.sin(a) * r * 1.25)], 50, 2)
            for u in trees:
                s.line([P(u, 0.42), P(u, 0.28)], 60, 2)
                for du, dv in ((0, -0.14), (-0.05, -0.08), (0.05, -0.08), (-0.03, -0.2), (0.03, -0.2)):
                    s.disc(*P(u + du, 0.28 + dv), 0.035, 205, 70, 1)
                for _ in range(10):
                    s.disc(*P(u + rng.uniform(-0.06, 0.06), 0.2 + rng.uniform(-0.1, 0.08)), 0.006, 90)
        else:
            s.rect(*P(0, 0.4), *P(1, 0.5), 222, 60, 1.5)
            for j in range(11):
                s.line([P(j * 0.1, 0.4), P(j * 0.1, 0.5)], 140, 1)
            s.line([P(0, 0.33), P(1, 0.33)], 60, 1.5)
            for j in range(11):
                s.line([P(j * 0.1, 0.33), P(j * 0.1, 0.4)], 70, 1)
            for u in trees:
                s.line([P(u, 0.33), P(u, 0.08)], 60, 2)
                for a, b in ((-0.06, 0.12), (0.06, 0.1), (-0.04, 0.02), (0.05, 0.04)):
                    s.line([P(u, 0.2), P(u + a, b)], 70, 1)
                for _ in range(4):
                    s.oval(*P(u + rng.uniform(-0.05, 0.05), rng.uniform(0.04, 0.16)), 0.008, 0.005, 120)
            for _ in range(12):
                s.oval(*P(rng.uniform(0.55, 0.98), rng.uniform(0.82, 0.96)), 0.008, 0.004, 120)
        s.line([(x0 + 0.04, 0.93), (x1 - 0.12, 0.93)], 150, 1)


def ty_anomaly(s, era, rng, note=""):
    # (a picture that's itself the clue: the books say the time was paid back, the field says it wasn't;
    # a street with the station that stood there long ago showing through it; two photographs of one
    # bank at one time that don't agree; two observers' sheets of one bank on one day that don't either)
    if "帳冊" in note and "田" in note:
        _ledger_fields(s, rng)
    elif "照片" in note and "橋" in note:
        _bridge_photos(s, rng)
    elif "手繪" in note:
        _mill_sketches(s, rng)
    elif "站房" in note or "重疊" in note:
        _overlap_scene(s, rng)
    else:
        sc_anomaly(s, rng)


def sc_table(s, rng):
    s.gradient(0, 0.72, 238, 228)
    s.rect(0, 0.72, 1, 1, 206)
    s.rect(0.66, 0.08, 0.88, 0.48, 245, 70, 2)
    s.line([(0.77, 0.08), (0.77, 0.48)], 70, 2)
    s.line([(0.66, 0.28), (0.88, 0.28)], 70, 2)
    s.disc(0.72, 0.16, 0.035, 250, 120, 1)
    _clock(s, 0.2, 0.2, 0.08, 3, 17, 245, 60)
    for x in (0.16, 0.84):
        s.rect(x - 0.035, 0.36, x + 0.035, 0.66, None, 60, 2)
        s.rect(x - 0.045, 0.66, x + 0.045, 0.7, 200, 60, 2)
        s.line([(x - 0.04, 0.7), (x - 0.04, 0.9)], 60, 2)
        s.line([(x + 0.04, 0.7), (x + 0.04, 0.9)], 60, 2)
    s.poly([(0.22, 0.56), (0.78, 0.56), (0.82, 0.64), (0.18, 0.64)], 222, 60, 2)
    for x in (0.22, 0.78):
        s.line([(x, 0.64), (x, 0.92)], 60, 3)
    for x in (0.3, 0.42, 0.58, 0.7):
        s.oval(x, 0.6, 0.045, 0.014, 246, 80, 1)
        s.oval(x, 0.6, 0.025, 0.007, None, 120, 1)
    for x in (0.36, 0.64):
        s.rect(x - 0.012, 0.54, x + 0.012, 0.585, 240, 80, 1)
    s.rect(0.49, 0.5, 0.51, 0.58, 200, 80, 1)
    s.line([(0.5, 0.5), (0.5, 0.42)], 80, 1)
    s.oval(0.5, 0.41, 0.012, 0.018, 230, 80, 1)
    s.poly([(0.52, 0.585), (0.6, 0.575), (0.61, 0.595), (0.53, 0.605)], 240, 80, 1)


SCENES = {"press": sc_press, "steam": sc_steam, "bastille": sc_bastille, "train": sc_train, "telegraph": sc_telegraph,
          "bulb": sc_bulb, "plane": sc_plane, "dove": sc_dove, "rebuild": sc_rebuild, "satellite": sc_satellite,
          "moon": sc_moon, "web": sc_web, "vault": sc_vault, "network": sc_network, "borrow": sc_borrow,
          "anomaly": sc_anomaly, "table": sc_table}


# ------------------------------------------------------------------ the pictures by kind (the written batches)
# User request ("報紙會是串接劇情的主要物件 ... 每個時期 ... 幾百張"): the editions written in batches don't
# get a picture drawn by hand - the few picked for one (see pictured) name its kind (pic_type, one of
# TYPED's) and describe it (pic); the kind is drawn as its era would look, and a few things the description names are
# added over it (a dragon far off, a glowing stone, glowing fish, a clock, flags, searchlights).

def era_of(order):
    return ("ancient" if order < 500 else "medieval" if order < 1500 else "early" if order < 1850
            else "industrial" if order < 1950 else "modern" if order < 2030 else "future")


def _sky_ground(s, horizon=0.74, sky=(228, 208), ground=180):
    s.gradient(0, horizon, sky[0], sky[1])
    s.rect(0, horizon, 1, 1, ground)


def _windows(s, x0, y0, x1, y1, rng, lit=None, dark=90):
    cols = max(1, int((x1 - x0) / 0.022))
    rows = max(1, int((y1 - y0) / 0.07))
    for r in range(rows):
        for c in range(cols):
            wx = x0 + (c + 0.25) * (x1 - x0) / cols
            wy = y0 + (r + 0.25) * (y1 - y0) / rows
            on = lit is not None and rng.random() < 0.35
            s.rect(wx, wy, wx + 0.45 * (x1 - x0) / cols, wy + 0.45 * (y1 - y0) / rows, lit if on else dark)


def _buildings(s, era, base, rng, x0=0.0, x1=1.0, tone=140, tall=0.35, lit=None):
    x = x0
    while x < x1:
        w = 0.05 + rng.random() * 0.07
        h = tall * (0.45 + rng.random() * 0.55)
        t = int(tone + (rng.random() - 0.5) * 30)
        if era == "ancient":
            top = base - h * 0.6
            s.rect(x, top, x + w, base, t, 70, 1)
            s.rect(x + w * 0.38, base - h * 0.25, x + w * 0.62, base, 60)
        elif era == "medieval":
            top = base - h * 0.75
            s.rect(x, top, x + w, base, t, 70, 1)
            s.poly([(x - 0.006, top), (x + w / 2, top - h * 0.3), (x + w + 0.006, top)], t - 30, 70, 1)
            s.rect(x + w * 0.4, base - h * 0.22, x + w * 0.6, base, 60)
        elif era == "early":
            top = base - h * 0.8
            s.rect(x, top, x + w, base, t, 70, 1)
            s.poly([(x, top), (x + w / 2, top - h * 0.25), (x + w, top)], t - 35, 70, 1)
            _windows(s, x + w * 0.1, top + h * 0.08, x + w * 0.9, base - h * 0.2, rng, lit)
        elif era == "industrial":
            top = base - h
            s.rect(x, top, x + w, base, t, 70, 1)
            if rng.random() < 0.3:
                s.rect(x + w * 0.6, top - h * 0.5, x + w * 0.75, top, t - 20)
            _windows(s, x + w * 0.08, top + h * 0.06, x + w * 0.92, base - h * 0.1, rng, lit)
        else:
            top = base - h * 1.6
            s.rect(x, top, x + w, base, t, 70, 1)
            _windows(s, x + w * 0.06, top + h * 0.05, x + w * 0.94, base - h * 0.05, rng, lit)
        x += w + 0.006


def _dragon(s, fx, fy, size, fill=45):
    """A long dragon in flight, far off: its body a wave, its wings spread, its head ahead."""
    k = s.h / s.w
    pts = [(fx + (t - 0.5) * size * 2.6 * k, fy + math.sin(t * math.tau * 1.1) * size * 0.2) for t in np.linspace(0, 1, 26)]
    for i in range(len(pts) - 1):
        taper = 1.0 - abs(i / 25.0 - 0.6) * 1.3
        s.line([pts[i], pts[i + 1]], fill, max(1.0, size * 70 * max(0.15, taper)))
    hx, hy = pts[-1]
    s.poly([(hx, hy - size * 0.08), (hx + size * 0.35 * k, hy), (hx, hy + size * 0.08)], fill)
    mx, my = pts[14]
    for sgn in (-1, 1):
        s.poly([(mx - size * 0.3 * k, my), (mx - size * 0.1 * k, my - size * (0.9 if sgn < 0 else 0.6)),
                (mx + size * 0.5 * k, my - size * (0.5 if sgn < 0 else 0.3)), (mx + size * 0.2 * k, my)], fill)


def _glowstone(s, fx, fy, hgt, rng, tone=85):
    """A standing stone, glowing faintly, the lines in it like running water."""
    k = s.h / s.w
    w = hgt * 0.3 * k
    s.glow(fx, fy - hgt * 0.5, hgt * 1.1, 246)
    s.poly([(fx - w, fy), (fx - w * 1.05, fy - hgt * 0.6), (fx - w * 0.45, fy - hgt), (fx + w * 0.4, fy - hgt * 0.95),
            (fx + w, fy - hgt * 0.5), (fx + w * 0.9, fy)], tone, 30, 2)
    for j in range(3):
        x = fx - w * 0.5 + j * w * 0.5
        s.line([(x + math.sin(t * 3 + j) * w * 0.15, fy - hgt * 0.1 - t * hgt * 0.75) for t in np.linspace(0, 1, 8)], 205, 1)


def _fish(s, fx, fy, size, fill, glow=False):
    k = s.h / s.w
    if glow:
        s.glow(fx, fy, size * 2.2, 248)
    s.oval(fx, fy, size, size * 0.38, fill, 40, 1)
    s.poly([(fx + size * k * 0.9, fy), (fx + size * k * 1.5, fy - size * 0.35), (fx + size * k * 1.5, fy + size * 0.35)], fill, 40, 1)
    s.disc(fx - size * k * 0.55, fy - size * 0.08, size * 0.07, 30)


def _ship(s, fx, fy, size, era, fill=70):
    k = s.h / s.w
    L = size * k
    s.poly([(fx - L, fy - size * 0.15), (fx + L, fy - size * 0.15), (fx + L * 0.8, fy + size * 0.1), (fx - L * 0.85, fy + size * 0.1)], fill, 30, 2)
    if era in ("ancient", "medieval"):
        s.line([(fx, fy - size * 0.15), (fx, fy - size * 1.1)], fill, 3)
        s.rect(fx - L * 0.45, fy - size * 1.0, fx + L * 0.45, fy - size * 0.45, 232, 60, 1)
    elif era == "early":
        for j, mx in enumerate((-0.5, 0.0, 0.5)):
            x = fx + mx * L
            s.line([(x, fy - size * 0.15), (x, fy - size * (1.25 - abs(mx) * 0.3))], fill, 3)
            for r in range(3):
                y = fy - size * (1.1 - abs(mx) * 0.3 - r * 0.3)
                s.rect(x - L * 0.18, y, x + L * 0.18, y + size * 0.24, 236, 60, 1)
    elif era == "industrial":
        s.rect(fx - L * 0.3, fy - size * 0.45, fx + L * 0.35, fy - size * 0.15, 200, 50, 1)
        s.rect(fx, fy - size * 0.85, fx + L * 0.15, fy - size * 0.45, 60)
        s.cloud(fx + L * 0.2, fy - size * 1.05, size * 0.35, 190, np.random.default_rng(5))
    else:
        for j in range(5):
            for r in range(2):
                x = fx - L * 0.8 + j * L * 0.28
                s.rect(x, fy - size * (0.35 + r * 0.18), x + L * 0.26, fy - size * (0.17 + r * 0.18), 120 + ((j + r) % 3) * 30, 50, 1)
        s.rect(fx + L * 0.65, fy - size * 0.75, fx + L * 0.85, fy - size * 0.15, 210, 50, 1)


def _crowd(s, y, rng, fill=55, rows=2, x0=0.0, x1=1.0):
    for r in range(rows):
        n = int((x1 - x0) * 38)
        for i in range(n):
            x = x0 + (i + rng.random() * 0.6) / max(1, n) * (x1 - x0)
            s.disc(x, y + r * 0.05, 0.024, fill + r * 12)
            s.oval(x, y + r * 0.05 + 0.055, 0.028, 0.04, fill + r * 12)


def _flag(s, fx, fy, hgt, fill=230):
    s.line([(fx, fy), (fx, fy - hgt)], 60, 2)
    s.rect(fx, fy - hgt, fx + hgt * 0.5 * s.h / s.w, fy - hgt * 0.7, fill, 60, 1)


def _mountains(s, base, tone, rng, peaks=4, high=0.3):
    pts = [(0, base)]
    for i in range(peaks * 2 + 1):
        x = i / (peaks * 2)
        y = base - (high * (0.6 + rng.random() * 0.4) if i % 2 else high * 0.15 * rng.random())
        pts.append((x, y))
    pts.append((1, base))
    s.poly(pts, tone)


def _tree(s, fx, fy, hgt, fill, bare=False):
    s.line([(fx, fy), (fx, fy - hgt * 0.5)], 60, 4)
    if bare:
        for a in (-0.6, -0.2, 0.3, 0.7):
            s.line([(fx, fy - hgt * 0.45), (fx + a * hgt * 0.4 * s.h / s.w, fy - hgt * (0.8 + abs(a) * 0.1))], 60, 2)
    else:
        s.oval(fx, fy - hgt * 0.7, hgt * 0.3, hgt * 0.3, fill)


def ty_city(s, era, rng):
    _sky_ground(s, 0.74)
    _buildings(s, era, 0.74, rng, tone=165, tall=0.42)
    if era == "ancient":
        s.rect(0.08, 0.34, 0.92, 0.4, 150, 60, 2)
        s.poly([(0.08, 0.34), (0.5, 0.22), (0.92, 0.34)], 140, 60, 2)
        for j in range(7):
            x = 0.12 + j * 0.125
            s.rect(x, 0.4, x + 0.025, 0.8, 200, 70, 1)
    else:
        _buildings(s, era, 0.86, rng, x0=0.0, x1=0.28, tone=118, tall=0.42)
        _buildings(s, era, 0.86, rng, x0=0.72, x1=1.0, tone=118, tall=0.42)
    for _ in range(8):
        s.person(0.3 + rng.random() * 0.4, 0.9 + rng.random() * 0.07, 0.2, 60)


def ty_build(s, era, rng):
    _sky_ground(s, 0.78)
    if era in ("ancient", "medieval"):
        s.oval(0.5, 0.78, 0.9, 0.16, None, 90, 6)
        for j in range(7):
            a = math.pi + j * math.pi / 6
            x, y = 0.5 + math.cos(a) * 0.9 * s.h / s.w, 0.78 + math.sin(a) * 0.16
            s.rect(x - 0.02, y - 0.16, x + 0.02, y, 140, 60, 1)
        s.rect(0.44, 0.5, 0.56, 0.72, 150, 60, 2)
        s.poly([(0.43, 0.5), (0.5, 0.36), (0.57, 0.5)], 130, 60, 2)
    elif era in ("early", "industrial"):
        s.rect(0.3, 0.32, 0.7, 0.8, 150, 60, 2)
        _windows(s, 0.33, 0.36, 0.67, 0.74, rng)
        for x in (0.28, 0.72):
            s.line([(x, 0.25), (x, 0.8)], 70, 2)
        for y in (0.3, 0.45, 0.6):
            s.line([(0.28, y), (0.72, y)], 70, 2)
    else:
        s.rect(0.36, 0.2, 0.52, 0.8, 160, 60, 2)
        _windows(s, 0.38, 0.22, 0.5, 0.78, rng)
        s.line([(0.62, 0.8), (0.62, 0.1)], 70, 3)
        s.line([(0.5, 0.12), (0.8, 0.12)], 70, 3)
        s.line([(0.75, 0.12), (0.75, 0.3)], 90, 1)
        s.rect(0.73, 0.3, 0.77, 0.33, 90)
    for j in range(4):
        x = 0.08 + j * 0.06
        s.rect(x, 0.82, x + 0.05, 0.86, 120, 50, 1)
        s.disc(x + 0.01, 0.87, 0.012, 60)
        s.disc(x + 0.04, 0.87, 0.012, 60)
    for _ in range(5):
        s.person(0.75 + rng.random() * 0.2, 0.9, 0.2, 60)


def ty_ruins(s, era, rng):
    _sky_ground(s, 0.8, (220, 205), 160)
    x = 0.02
    while x < 0.95:
        w = 0.08 + rng.random() * 0.1
        top = 0.3 + rng.random() * 0.3
        s.poly([(x, 0.82), (x, top + 0.05), (x + w * 0.3, top), (x + w * 0.5, top + 0.08), (x + w * 0.7, top + 0.02), (x + w, top + 0.12), (x + w, 0.82)], 130, 50, 1)
        s.rect(x + w * 0.3, top + 0.15, x + w * 0.6, top + 0.28, 215)
        x += w + 0.04
    for _ in range(20):
        s.poly([(rng.random(), 0.86), (rng.random(), 0.8), (rng.random(), 0.88)], 120 + int(rng.random() * 40))
    for _ in range(6):
        _tree(s, rng.random(), 0.86, 0.14, 120)


def ty_farm(s, era, rng):
    _sky_ground(s, 0.55, (230, 214), 190)
    for j in range(12):
        s.line([(0.5 + (j - 6) * 0.02, 0.55), ((j - 6) * 0.2 + 0.5, 1.0)], 150, 2)
    if era == "ancient":
        s.rect(0.06, 0.32, 0.3, 0.58, 160, 60, 2)
        s.rect(0.15, 0.44, 0.2, 0.58, 60)
        for j in range(5):
            x = 0.36 + j * 0.06
            s.poly([(x - 0.02, 0.7), (x + 0.02, 0.7), (x + 0.025, 0.62), (x - 0.025, 0.62)], 140, 50, 1)
            s.oval(x, 0.61, 0.03, 0.012, 200)
    else:
        s.rect(0.06, 0.36, 0.26, 0.58, 150, 60, 2)
        s.poly([(0.05, 0.36), (0.16, 0.24), (0.27, 0.36)], 120, 60, 2)
        for j in range(6):
            x = 0.38 + j * 0.1
            s.poly([(x - 0.025, 0.8), (x, 0.64), (x + 0.025, 0.8)], 200, 60, 1)
    s.person(0.82, 0.86, 0.26, 60, arm=(0.78, 0.8))


def _dinner_pickup(s, rng):
    """A housing estate's community hall at dinner time, still busy: on the wall the families' meal list
    and the sign-up sheet for the next meal; at the long table one volunteer checks the paper meal slips,
    numbered in the order they were handed out, another passes a boxed dinner across to the first of a
    queue - an old man with a stick, a parent with a child - and by the table the insulated bags for the
    meals carried to people's doors (the clue: the transfers stopped, so the people who came home each
    evening could not, and the neighbours fed their families). People still at it - not a ruin."""
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.8, 1, 1, 180)
    for j in range(4):
        s.line([(0, 0.84 + j * 0.045), (1, 0.84 + j * 0.045)], 165, 1)
    f = kai(s.h * 0.048, True)
    fs = kai(s.h * 0.036, True)
    s.rect(0.04, 0.08, 0.25, 0.46, 240, 70, 1.5)
    s.d.text(s.P(0.06, 0.1), "供餐名冊", font=f, fill=40)
    for r in range(6):
        y = 0.2 + r * 0.042
        s.line([(0.05, y), (0.24, y)], 150, 1)
        s.line([(0.07, y + 0.022), (0.15 - (r % 3) * 0.015, y + 0.022)], 110, 1.5)
        if r % 2 == 0:
            s.line([(0.2, y + 0.02), (0.21, y + 0.03), (0.23, y + 0.008)], 60, 2)
    s.line([(0.18, 0.2), (0.18, 0.45)], 150, 1)
    s.rect(0.29, 0.1, 0.47, 0.42, 244, 70, 1.5)
    s.d.text(s.P(0.305, 0.12), "下次用餐", font=fs, fill=40)
    for r in range(5):
        y = 0.21 + r * 0.04
        s.rect(0.305, y, 0.325, y + 0.022, 250, 70, 1)
        s.line([(0.335, y + 0.014), (0.45 - (r % 2) * 0.03, y + 0.014)], 120, 1.5)
        if r < 3:
            s.line([(0.307, y + 0.01), (0.315, y + 0.02), (0.327, y - 0.004)], 50, 2)
    for x, y in ((0.06, 0.08), (0.23, 0.08), (0.31, 0.1), (0.45, 0.1)):
        s.disc(x, y, 0.008, 90)
    # (the window: evening outside, the next block's windows lit)
    for j in range(32):
        y = 0.1 + j * 0.01
        s.rect(0.6, y, 0.95, y + 0.01, int(120 + j * 1.6))
    s.poly([(0.6, 0.42), (0.6, 0.3), (0.68, 0.3), (0.68, 0.24), (0.8, 0.24), (0.8, 0.32), (0.88, 0.32), (0.88, 0.27),
            (0.95, 0.27), (0.95, 0.42)], 90)
    for x, y in ((0.62, 0.33), (0.65, 0.37), (0.71, 0.27), (0.75, 0.31), (0.77, 0.36), (0.83, 0.35), (0.91, 0.3)):
        s.rect(x, y, x + 0.018, y + 0.025, 232)
    s.rect(0.6, 0.1, 0.95, 0.42, None, 60, 2)
    s.line([(0.775, 0.1), (0.775, 0.42)], 60, 2)
    s.rect(0.59, 0.42, 0.96, 0.44, 190, 60, 1)
    # (the two volunteers behind the table, then the table and its cloth over them)
    s.person(0.36, 0.86, 0.42, 80)
    s.person(0.57, 0.86, 0.42, 66)
    s.rect(0.2, 0.6, 0.66, 0.64, 150, 50, 1.5)
    s.rect(0.21, 0.64, 0.65, 0.79, 202, 60, 1.5)
    for x in (0.32, 0.43, 0.54):
        s.line([(x, 0.64), (x, 0.79)], 186, 1)
    s.line([(0.36, 0.86 - 0.42 * 0.7), (0.29, 0.56)], 80, 3)
    s.rect(0.205, 0.44, 0.3, 0.6, 246, 60, 1.5)
    s.rect(0.235, 0.425, 0.27, 0.45, 80)
    fn = serif(s.h * 0.032, 800)
    for j in range(3):
        y = 0.46 + j * 0.043
        s.d.text(s.P(0.212, y), str(j + 1), font=fn, fill=40)
        s.line([(0.232, y + 0.024), (0.29 - (j % 2) * 0.02, y + 0.024)], 120, 1.5)
    for k in range(3):
        for j in range(3):
            x, y = 0.44 + k * 0.06, 0.574 - j * 0.026
            s.rect(x, y, x + 0.05, y + 0.026, 232 - ((j + k) % 2) * 22, 60, 1)
            s.line([(x, y + 0.008), (x + 0.05, y + 0.008)], 120, 1)
    s.line([(0.57, 0.86 - 0.42 * 0.7), (0.69, 0.59)], 66, 3)
    s.rect(0.67, 0.565, 0.73, 0.595, 232, 60, 1)
    s.line([(0.67, 0.574), (0.73, 0.574)], 120, 1)
    # (the queue: the first holding out his hands, an old man with a stick, a parent and child)
    s.person(0.76, 0.95, 0.36, 70, arm=(0.725, 0.6))
    s.person(0.84, 0.95, 0.33, 96)
    s.line([(0.865, 0.95 - 0.33 * 0.6), (0.875, 0.95)], 60, 2.5)
    s.person(0.92, 0.95, 0.35, 84)
    s.person(0.965, 0.95, 0.2, 110)
    s.line([(0.92, 0.95 - 0.35 * 0.6), (0.965, 0.95 - 0.2 * 0.62)], 84, 2.5)
    for x0 in (0.04, 0.11):
        s.rect(x0, 0.7, x0 + 0.06, 0.8, 150, 50, 1.5)
        s.line([(x0 + 0.015, 0.7), (x0 + 0.02, 0.67), (x0 + 0.04, 0.67), (x0 + 0.045, 0.7)], 60, 2)
        s.rect(x0 + 0.01, 0.73, x0 + 0.05, 0.76, 220)


def _shoe(s, x, y, L, fill, sole=60):
    """A small shoe seen from the side, its toe to the left: L long (of the width), standing on y."""
    k = s.h / s.w
    hgt = L / k * 0.45
    s.poly([(x - L / 2, y), (x + L / 2, y), (x + L / 2, y - hgt), (x + L * 0.2, y - hgt),
            (x - L * 0.05, y - hgt * 0.55), (x - L / 2, y - hgt * 0.4)], fill, 40, 1.5)
    s.rect(x - L / 2, y - hgt * 0.16, x + L / 2, y, sole)


def _repair_counter(s, rng):
    """A village co-operative's counter in the autumn of 2071, still open: on the shelves behind, mended
    things waiting to be fetched - shoes, folded clothes, a kettle, a lamp, a radio - each with its paper
    claim slip; on the counter a pair of children's shoes with new soles and their slip tied on, a stack of
    mended clothes and the slip book; the clerk handing over a parcel to the first of a short queue - a
    resident holding out a slip, a parent with a child, an old woman with a bag; a notice on the counter's
    front (the clue: the cross-district deliveries are held up, so things come back late or are mended by
    the local tailors, and what is not fetched is kept). People still at it - not a ruin."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.82, 1, 1, 176)
    for j in range(5):
        s.line([(0, 0.85 + j * 0.035), (1, 0.85 + j * 0.035)], 160, 1)
    # (the signs and the shoes are drawn large: the newspaper's frame is wide and low, and halftone loses
    # anything small)
    s.rect(0.64, 0.05, 0.96, 0.23, 246, 30, 2.5)
    s.d.text(s.P(0.67, 0.075), "送修領取", font=kai(s.h * 0.12, True), fill=20)
    # (the shelves behind, mended things on them, each with its slip)
    s.rect(0.03, 0.06, 0.5, 0.52, 110, 40, 2.5)
    s.rect(0.045, 0.075, 0.485, 0.52, 186)
    for y in (0.2, 0.35, 0.5):
        s.rect(0.04, y, 0.49, y + 0.016, 128, 40, 1.5)

    def slip(x, y):
        s.line([(x, y), (x + 0.012, y + 0.02)], 40, 1)
        s.rect(x + 0.006, y + 0.02, x + 0.032, y + 0.05, 248, 40, 1)
        s.line([(x + 0.011, y + 0.032), (x + 0.027, y + 0.032)], 120, 1)

    for i, x in enumerate((0.08, 0.17, 0.26)):
        _shoe(s, x - 0.02, 0.2, 0.036, 150 - i * 30)
        _shoe(s, x + 0.02, 0.2, 0.036, 150 - i * 30)
        slip(x + 0.035, 0.14)
    for j in range(4):
        s.rect(0.33, 0.185 - j * 0.025, 0.46, 0.2 - j * 0.025, 236 - (j % 2) * 70, 40, 1)
    slip(0.455, 0.1)
    s.oval(0.1, 0.31, 0.045, 0.04, 92, 40, 1.5)
    s.line([(0.125, 0.29), (0.15, 0.27)], 40, 3)
    s.oval(0.1, 0.27, 0.03, 0.01, 60)
    slip(0.14, 0.29)
    s.rect(0.2, 0.27, 0.32, 0.35, 70, 40, 1.5)
    s.disc(0.24, 0.31, 0.025, 200, 40, 1)
    for j in range(3):
        s.line([(0.275, 0.29 + j * 0.02), (0.31, 0.29 + j * 0.02)], 200, 1.5)
    slip(0.315, 0.26)
    s.line([(0.41, 0.35), (0.41, 0.29)], 40, 3)
    s.poly([(0.375, 0.29), (0.445, 0.29), (0.43, 0.24), (0.39, 0.24)], 230, 40, 1.5)
    s.rect(0.39, 0.34, 0.43, 0.35, 60)
    slip(0.45, 0.27)
    for i in range(5):
        x = 0.06 + i * 0.087
        s.rect(x, 0.41, x + 0.065, 0.5, 150 + (i % 3) * 35, 40, 1.5)
        slip(x + 0.02, 0.4)
    # (the clerk behind the counter beside the shelves, handing the parcel across)
    s.person(0.58, 0.82, 0.44, 62, arm=(0.68, 0.53))
    s.rect(0.665, 0.5, 0.725, 0.55, 216, 40, 1.5)
    s.line([(0.695, 0.5), (0.695, 0.55)], 90, 1.5)
    s.rect(0.03, 0.56, 0.68, 0.6, 166, 40, 2)
    s.rect(0.04, 0.6, 0.67, 0.86, 126, 40, 2)
    # (on the counter: the mended children's shoes with their slip tied on, mended clothes, the slip book)
    _shoe(s, 0.09, 0.56, 0.075, 240, sole=30)
    _shoe(s, 0.175, 0.56, 0.075, 240, sole=30)
    s.line([(0.205, 0.52), (0.23, 0.47)], 30, 2)
    s.rect(0.218, 0.4, 0.29, 0.475, 252, 30, 2)
    for j in range(2):
        s.line([(0.228, 0.42 + j * 0.022), (0.28, 0.42 + j * 0.022)], 90, 1.5)
    for j in range(3):
        s.rect(0.3, 0.56 - (j + 1) * 0.022, 0.41, 0.56 - j * 0.022, 210 - (j % 2) * 60, 40, 1)
    s.rect(0.33, 0.5, 0.36, 0.515, 120)
    s.poly([(0.43, 0.56), (0.44, 0.535), (0.475, 0.53), (0.51, 0.535), (0.52, 0.56)], 244, 40, 1.5)
    s.line([(0.475, 0.53), (0.475, 0.56)], 110, 1)
    # (the notice on the counter's front)
    s.rect(0.15, 0.63, 0.52, 0.83, 248, 30, 2.5)
    s.d.text(s.P(0.18, 0.655), "持單領取", font=kai(s.h * 0.12, True), fill=20)
    # (the queue: one holding out a slip, a parent and child, an old woman with a bag)
    s.person(0.77, 0.96, 0.4, 58, arm=(0.715, 0.6))
    s.rect(0.7, 0.585, 0.725, 0.615, 250, 40, 1)
    s.person(0.85, 0.96, 0.38, 84)
    s.person(0.895, 0.96, 0.22, 104)
    s.line([(0.85, 0.96 - 0.38 * 0.6), (0.895, 0.96 - 0.22 * 0.62)], 84, 2.5)
    s.person(0.955, 0.96, 0.34, 72)
    s.rect(0.975, 0.79, 1.0, 0.85, 150, 40, 1.5)


def _tool_station(s, rng):
    """A neighbourhood tool-lending post in the autumn of 2071, still open: a pegboard of saws, hammers,
    shears, a rake and a spade, each tool's outline painted behind it - a few outlines empty where tools
    are out on loan - and a tag on each; at the counter the clerk ticking the lending book, a notice on the
    counter's front, and a short queue - one resident bringing back a hammer, one carrying a window frame
    to sign up for next time, an older man waiting (the clue: the cross-district loans are held up, so the
    street lends what it has and books the rest for later). People still at it - not a ruin. Laid out for
    the newspaper's wide, low frame, the signs drawn large so the halftone keeps them."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.82, 1, 1, 176)
    for j in range(5):
        s.line([(0, 0.85 + j * 0.035), (1, 0.85 + j * 0.035)], 160, 1)
    s.rect(0.64, 0.05, 0.96, 0.23, 246, 30, 2.5)
    s.d.text(s.P(0.665, 0.075), "工具互助站", font=kai(s.h * 0.11, True), fill=20)
    # (the pegboard: a frame, a pale board dotted with holes, each tool hung over its painted outline)
    s.rect(0.03, 0.05, 0.52, 0.54, 110, 30, 2.5)
    s.rect(0.045, 0.065, 0.505, 0.525, 196)
    for r in range(9):
        for c in range(26):
            s.disc(0.055 + c * 0.0175, 0.08 + r * 0.05, 0.004, 160)

    def tag(x, y):
        s.line([(x, y), (x + 0.008, y + 0.025)], 30, 1)
        s.rect(x + 0.002, y + 0.025, x + 0.022, y + 0.055, 250, 30, 1)

    def saw(x, y, out=False):
        f, o = (None, 120) if out else (232, 30)
        s.poly([(x, y), (x + 0.11, y + 0.02), (x + 0.11, y + 0.07), (x, y + 0.06)], f, o, 2)
        if not out:
            for j in range(10):
                xx = x + 0.008 + j * 0.0105
                s.line([(xx, y + 0.06 + j * 0.001), (xx + 0.005, y + 0.07)], 30, 1)
            s.rect(x - 0.03, y + 0.01, x + 0.003, y + 0.055, 60, 30, 2)

    def hammer(x, y, out=False):
        f, o = (None, 120) if out else (60, 30)
        s.rect(x - 0.006, y + 0.03, x + 0.006, y + 0.18, None if out else 150, o, 2)
        s.rect(x - 0.03, y, x + 0.03, y + 0.035, f, o, 2)

    def spade(x, y, out=False):
        f, o = (None, 120) if out else (90, 30)
        s.rect(x - 0.005, y, x + 0.005, y + 0.3, None if out else 150, o, 2)
        s.poly([(x - 0.025, y + 0.3), (x + 0.025, y + 0.3), (x + 0.02, y + 0.4), (x, y + 0.43), (x - 0.02, y + 0.4)], f, o, 2)

    def rake(x, y):
        s.rect(x - 0.005, y + 0.06, x + 0.005, y + 0.42, 150, 30, 2)
        s.rect(x - 0.04, y + 0.03, x + 0.04, y + 0.06, 60, 30, 2)
        for j in range(7):
            xx = x - 0.035 + j * 0.0117
            s.line([(xx, y + 0.03), (xx, y)], 30, 2.5)

    def shears(x, y):
        s.poly([(x, y + 0.12), (x - 0.03, y), (x - 0.015, y)], 220, 30, 1.5)
        s.poly([(x, y + 0.12), (x + 0.03, y), (x + 0.015, y)], 220, 30, 1.5)
        s.line([(x - 0.012, y + 0.12), (x - 0.03, y + 0.2)], 60, 4)
        s.line([(x + 0.012, y + 0.12), (x + 0.03, y + 0.2)], 60, 4)

    saw(0.09, 0.09)
    tag(0.21, 0.08)
    saw(0.27, 0.09, out=True)
    hammer(0.08, 0.22)
    tag(0.1, 0.21)
    hammer(0.15, 0.22, out=True)
    hammer(0.22, 0.22)
    tag(0.24, 0.21)
    shears(0.32, 0.22)
    tag(0.35, 0.2)
    spade(0.41, 0.08)
    tag(0.43, 0.07)
    rake(0.47, 0.08)
    spade(0.37, 0.08, out=True)
    for j in range(3):
        x = 0.07 + j * 0.06
        s.rect(x, 0.43, x + 0.045, 0.5, 120 + j * 40, 30, 1.5)
    # (the clerk behind the counter, beside the board, ticking the lending book)
    s.person(0.585, 0.82, 0.44, 62, arm=(0.53, 0.54))
    s.rect(0.03, 0.56, 0.68, 0.6, 166, 30, 2)
    s.rect(0.04, 0.6, 0.67, 0.86, 126, 30, 2)
    s.poly([(0.43, 0.56), (0.44, 0.52), (0.5, 0.515), (0.56, 0.52), (0.57, 0.56)], 246, 30, 1.5)
    s.line([(0.5, 0.515), (0.5, 0.56)], 110, 1)
    for j in range(3):
        y = 0.527 + j * 0.01
        s.line([(0.45, y), (0.49, y)], 120, 1)
        s.line([(0.51, y), (0.55, y)], 120, 1)
    hammer(0.2, 0.43)
    s.rect(0.2 - 0.03, 0.43, 0.2 + 0.03, 0.465, 60, 30, 2)
    s.rect(0.27, 0.52, 0.36, 0.56, 150, 30, 1.5)
    # (the notice on the counter's front)
    s.rect(0.12, 0.63, 0.55, 0.83, 248, 30, 2.5)
    s.d.text(s.P(0.15, 0.655), "用畢請交回", font=kai(s.h * 0.11, True), fill=20)
    # (the queue: one bringing back a hammer, one with a window frame to book, an older man)
    s.person(0.75, 0.96, 0.4, 58, arm=(0.7, 0.6))
    s.rect(0.685, 0.57, 0.705, 0.63, 60, 30, 1.5)
    s.person(0.85, 0.96, 0.38, 84, arm=(0.83, 0.7))
    s.rect(0.79, 0.52, 0.88, 0.8, None, 40, 4)
    s.line([(0.835, 0.52), (0.835, 0.8)], 40, 3)
    s.line([(0.79, 0.66), (0.88, 0.66)], 40, 3)
    s.person(0.94, 0.96, 0.36, 100)
    s.line([(0.965, 0.96 - 0.36 * 0.6), (0.975, 0.96)], 60, 2.5)


def _laundry(s, rng):
    """A neighbourhood's public laundry in the autumn of 2071, still in use: a row of washing machines, one
    stopped with a paper on its door while its part is on the way; above them the station's sign and a
    shelf of basins lent out for washing by hand; on the wall the board of the next turns, each household's
    name tag hung in its slot; through the window the washing out on the line; residents taking turns - one
    loading a machine, one moving a name tag on the board, one carrying a basket of clean washing out to
    hang (the clue: the deliveries are late, so the street shares what still runs and keeps everyone's
    turn for next time). People still at it - not a ruin. Laid out for the newspaper's wide, low frame,
    the signs and tags drawn large so the halftone keeps them."""
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.82, 1, 1, 178)
    for j in range(5):
        s.line([(0, 0.85 + j * 0.035), (1, 0.85 + j * 0.035)], 160, 1)
    for i in range(14):
        s.line([(i * 0.075, 0.82), (i * 0.075 - 0.03, 1)], 160, 1)
    # (the window, the washing out on the line beyond it)
    s.rect(0.03, 0.06, 0.25, 0.52, 238, 30, 3)
    s.rect(0.035, 0.42, 0.245, 0.515, 196)
    for x in (0.05, 0.23):
        s.line([(x, 0.15), (x, 0.47)], 70, 3)
    sag = [(0.05 + t * 0.018, 0.16 + 0.025 * math.sin(t / 10 * math.pi)) for t in range(11)]
    s.line(sag, 40, 2)
    for i, (x, kind, tone) in enumerate(((0.065, "shirt", 250), (0.1, "towel", 150), (0.13, "shirt", 196),
                                         (0.168, "towel", 240), (0.2, "shirt", 120))):
        y = 0.16 + 0.025 * math.sin((x - 0.05) / 0.018 / 10 * math.pi)
        if kind == "shirt":
            s.poly([(x - 0.014, y), (x + 0.014, y), (x + 0.02, y + 0.06), (x + 0.012, y + 0.05), (x + 0.012, y + 0.17),
                    (x - 0.012, y + 0.17), (x - 0.012, y + 0.05), (x - 0.02, y + 0.06)], tone, 30, 1.5)
        else:
            s.rect(x - 0.012, y, x + 0.012, y + 0.2, tone, 30, 1.5)
    s.line([(0.14, 0.06), (0.14, 0.52)], 30, 3)
    # (the board of the next turns: a name tag hung in each household's slot)
    s.rect(0.28, 0.04, 0.58, 0.5, 244, 30, 2.5)
    s.d.text(s.P(0.3, 0.06), "下次使用時段", font=kai(s.h * 0.085, True), fill=20)
    s.line([(0.285, 0.17), (0.575, 0.17)], 40, 2)
    names = "王林陳李張吳"
    for i, ch in enumerate(names):
        c, r = i % 3, i // 3
        x = 0.3 + c * 0.093
        y = 0.19 + r * 0.155
        s.line([(x + 0.025, y), (x + 0.025, y + 0.02)], 30, 2)
        s.rect(x, y + 0.02, x + 0.05, y + 0.125, 250, 30, 2)
        s.d.text(s.P(x + 0.009, y + 0.03), ch, font=kai(s.h * 0.08, True), fill=15)
        s.rect(x + 0.056, y + 0.04, x + 0.085, y + 0.06, 90)
        s.rect(x + 0.056, y + 0.08, x + 0.078, y + 0.1, 150)
    # (the station's sign and the shelf of basins lent out for washing by hand)
    s.rect(0.64, 0.04, 0.95, 0.17, 246, 30, 2.5)
    s.d.text(s.P(0.665, 0.055), "公共洗衣站", font=kai(s.h * 0.095, True), fill=20)
    s.rect(0.6, 0.31, 0.97, 0.33, 120, 30, 1.5)
    for i in range(4):
        x = 0.63 + i * 0.09
        for j in range(3):
            s.poly([(x - 0.032, 0.31 - j * 0.03), (x + 0.032, 0.31 - j * 0.03), (x + 0.024, 0.285 - j * 0.03),
                    (x - 0.024, 0.285 - j * 0.03)], 200 - j * 25, 30, 1.5)
    # (the row of washing machines, the middle one stopped, a paper on its door)
    for i in range(3):
        x0 = 0.6 + i * 0.124
        s.rect(x0, 0.4, x0 + 0.114, 0.82, 236, 30, 2.5)
        s.rect(x0, 0.4, x0 + 0.114, 0.47, 200, 30, 1.5)
        s.disc(x0 + 0.085, 0.435, 0.018, 90)
        s.disc(x0 + 0.057, 0.63, 0.13, 110, 30, 3)
        s.disc(x0 + 0.057, 0.63, 0.09, 176 if i != 1 else 210)
        if i == 1:
            s.rect(x0 + 0.012, 0.5, x0 + 0.102, 0.72, 250, 30, 2)
            s.d.text(s.P(x0 + 0.018, 0.555), "暫停", font=kai(s.h * 0.085, True), fill=15)
    # (the residents taking turns)
    s.person(0.32, 0.97, 0.46, 70, arm=(0.27, 0.75))
    s.oval(0.26, 0.78, 0.07, 0.04, 150, 30, 2)
    for j in range(3):
        s.oval(0.245 + j * 0.014, 0.75, 0.025, 0.02, 230 - j * 30, 30, 1)
    s.person(0.445, 0.97, 0.48, 58, arm=(0.47, 0.43))
    s.person(0.56, 0.97, 0.44, 84, arm=(0.63, 0.62))
    s.oval(0.585, 0.92, 0.04, 0.025, 150, 30, 2)


def ty_market(s, era, rng, note=""):
    if "洗衣" in note:
        # (the public laundry sharing what still runs, the turns kept - the picture is the clue)
        _laundry(s, rng)
        return
    if "工具" in note:
        # (the street's tool-lending post, the loans held up - the picture is the clue)
        _tool_station(s, rng)
        return
    if "收件單" in note or "送修" in note:
        # (the co-operative's counter of mended things waiting to be fetched - the picture is the clue)
        _repair_counter(s, rng)
        return
    if "領餐" in note or "便當" in note:
        # (the community hall handing out the families' dinners - the picture is the clue)
        _dinner_pickup(s, rng)
        return
    _sky_ground(s, 0.7)
    _buildings(s, era, 0.7, rng, tone=170, tall=0.3)
    for j in range(5):
        x = 0.04 + j * 0.2
        s.rect(x, 0.62, x + 0.15, 0.78, 150, 60, 1)
        for k2 in range(5):
            s.poly([(x + k2 * 0.03, 0.62), (x + k2 * 0.03 + 0.015, 0.55), (x + k2 * 0.03 + 0.03, 0.62)], 230 if k2 % 2 else 120, 60, 1)
        for k2 in range(3):
            s.disc(x + 0.03 + k2 * 0.045, 0.65, 0.025, 200 - k2 * 40)
    _crowd(s, 0.82, rng, 60, 2)


def _cold_store(s, rng):
    """Inside a harbour warehouse: the stone-time chiller standing idle with a cover half over it and a
    band across its door, the old cold store opposite mended with new panels and its heavy door open,
    two fishers carrying crates of fish across to it, and on a crate in front the shipping slips with
    their far destinations struck out and nearer ones written in (the clue: the time ran short and
    people went back to the old ways). People still at work - not a ruin."""
    s.rect(0, 0, 1, 1, 200)
    for j in range(16):
        x = j / 15
        s.line([(x, 0.08), (x, 0.74)], 186, 1)
    s.rect(0, 0, 1, 0.08, 150)
    for x in (0.0, 0.33, 0.66, 1.0):
        s.line([(x, 0.08), (0.5, -0.1)], 120, 3)
    s.rect(0, 0.74, 1, 1, 168)
    for j in range(5):
        s.line([(0, 0.78 + j * 0.05), (1, 0.78 + j * 0.05)], 156, 1)
    # (the big door open on the harbour: sky, water, two boats tied up)
    s.rect(0.38, 0.14, 0.62, 0.74, 236, 60, 3)
    s.rect(0.38, 0.46, 0.62, 0.74, 176)
    for j in range(5):
        y = 0.5 + j * 0.05
        s.line([(0.39 + (j % 2) * 0.04, y), (0.55 + (j % 2) * 0.04, y)], 205, 1)
    for x, w in ((0.44, 0.06), (0.55, 0.045)):
        s.poly([(x - w, 0.44), (x + w, 0.44), (x + w * 0.8, 0.48), (x - w * 0.8, 0.48)], 90)
        s.line([(x, 0.44), (x, 0.24)], 80, 2)
        s.line([(x, 0.26), (x + w * 0.9, 0.42)], 120, 1)
    s.rect(0.04, 0.24, 0.24, 0.74, 150, 50, 2)
    s.rect(0.06, 0.28, 0.22, 0.6, 128, 60, 1)
    s.poly([(0.1, 0.33), (0.12, 0.3), (0.16, 0.31), (0.17, 0.36), (0.15, 0.41), (0.11, 0.4)], 96, 60, 1)
    s.rect(0.08, 0.63, 0.12, 0.66, 70)
    s.poly([(0.03, 0.22), (0.17, 0.22), (0.19, 0.5), (0.13, 0.46), (0.07, 0.52), (0.02, 0.44)], 226, 90, 1.5)
    s.line([(0.03, 0.5), (0.25, 0.38)], 60, 7)
    s.line([(0.03, 0.5), (0.25, 0.38)], 215, 2)
    s.rect(0.7, 0.18, 0.97, 0.74, 176, 50, 2)
    s.rect(0.72, 0.22, 0.95, 0.74, 70)
    s.poly([(0.72, 0.22), (0.64, 0.26), (0.64, 0.76), (0.72, 0.74)], 205, 50, 2)
    for y in (0.36, 0.6):
        s.rect(0.645, y, 0.66, y + 0.04, 90)
    for x0, y0 in ((0.86, 0.2), (0.7, 0.62)):
        s.rect(x0, y0, x0 + 0.08, y0 + 0.08, 220, 70, 1)
    for k in range(3):
        for j in range(2):
            s.rect(0.75 + k * 0.06, 0.6 - j * 0.07, 0.8 + k * 0.06, 0.66 - j * 0.07, 150, 60, 1)
    s.line([(0.66, 0.74), (0.6, 0.86)], 110, 2)
    for i, x in enumerate((0.3, 0.52)):
        s.person(x, 0.9, 0.34, 60, arm=(x + 0.06, 0.66))
        s.rect(x + 0.02, 0.62, x + 0.12, 0.69, 130, 50, 1.5)
        for f in range(3):
            fx = x + 0.04 + f * 0.03
            s.poly([(fx, 0.62), (fx - 0.012, 0.575), (fx + 0.012, 0.575)], 210, 50, 1)
    s.rect(0.72, 0.84, 0.97, 0.98, 140, 50, 1.5)
    for k, (x0, y0) in enumerate(((0.74, 0.78), (0.82, 0.8))):
        s.rect(x0, y0, x0 + 0.13, y0 + 0.12, 246, 80, 1)
        for j in range(3):
            y = y0 + 0.025 + j * 0.03
            s.line([(x0 + 0.015, y), (x0 + 0.11, y)], 140, 1.5)
        s.line([(x0 + 0.015, y0 + 0.055), (x0 + 0.11, y0 + 0.055)], 40, 2.5)
        s.line([(x0 + 0.03, y0 + 0.1), (x0 + 0.1, y0 + 0.095)], 40, 2)


def ty_harbor(s, era, rng, note=""):
    if "冰庫" in note:
        # (the idle stone-time chiller and the mended cold store - the picture is the clue)
        _cold_store(s, rng)
        return
    s.gradient(0, 0.6, 228, 210)
    _buildings(s, era, 0.6, rng, x0=0.0, x1=0.45, tone=165, tall=0.28)
    s.rect(0, 0.6, 1, 1, 160)
    for j in range(10):
        y = 0.64 + j * 0.035
        s.line([(0.36, y), (1.0, y + 0.005)], 185, 1)
    s.rect(0, 0.62, 0.34, 1, 140, 60, 2)
    for j in range(4):
        x = 0.04 + j * 0.07
        s.rect(x, 0.66, x + 0.05, 0.72, 110, 50, 1)
        s.oval(x + 0.03, 0.78, 0.025, 0.035, 120, 50, 1)
    _ship(s, 0.62, 0.74, 0.16, era)
    if rng.random() < 0.7:
        _ship(s, 0.88, 0.66, 0.08, era, 100)
    s.person(0.2, 0.92, 0.22, 60)


def ty_voyage(s, era, rng):
    s.gradient(0, 0.55, 225, 205)
    _mountains(s, 0.55, 165, rng, 3, 0.22)
    s.rect(0, 0.55, 1, 1, 150)
    for j in range(14):
        y = 0.58 + j * 0.03
        for i in range(10):
            x = i * 0.1 + (j % 2) * 0.05
            s.line([(x, y), (x + 0.04, y - 0.006), (x + 0.08, y)], 175, 1)
    for j in range(3):
        s.cloud(0.6 + j * 0.15, 0.3 + j * 0.03, 0.08, 205, rng)
    _ship(s, 0.32, 0.72, 0.15, era)
    _ship(s, 0.6, 0.64, 0.08, era, 100)


def ty_aftermath(s, era, rng):
    sc_dove(s, rng)


def ty_treaty(s, era, rng):
    s.gradient(0, 1, 218, 196)
    for x in (0.2, 0.8):
        _flag(s, x, 0.55, 0.3)
    s.rect(0.36, 0.08, 0.64, 0.42, 205, 60, 2)
    s.poly([(0.12, 0.7), (0.88, 0.7), (0.94, 0.82), (0.06, 0.82)], 150, 50, 2)
    for x in (0.12, 0.88):
        s.line([(x, 0.82), (x, 0.98)], 60, 3)
    for x in (0.34, 0.5, 0.66):
        s.rect(x - 0.05, 0.71, x + 0.05, 0.77, 245, 70, 1)
        s.line([(x + 0.02, 0.74), (x + 0.06, 0.69)], 40, 2)
    for x in (0.3, 0.7):
        s.person(x, 0.72, 0.3, 55)


def ty_ceremony(s, era, rng):
    if era in ("ancient", "medieval"):
        _sky_ground(s, 0.7)
        s.rect(0.42, 0.5, 0.58, 0.7, 150, 60, 2)
        s.glow(0.5, 0.44, 0.2, 245)
        s.poly([(0.47, 0.5), (0.5, 0.38), (0.53, 0.5)], 230)
        _crowd(s, 0.78, rng, 60, 2)
        return
    s.gradient(0, 0.4, 225, 208)
    s.oval(0.5, 0.75, 1.6, 0.42, 150, 60, 2)
    s.oval(0.5, 0.8, 1.05, 0.22, 185, 60, 2)
    for j in range(4):
        y = 0.42 + j * 0.06
        _crowd(s, y, rng, 70 + j * 15, 1, 0.02, 0.98)
    for j in range(7):
        _flag(s, 0.1 + j * 0.13, 0.42, 0.12, 230 if j % 2 else 120)
    for j in range(6):
        s.person(0.3 + j * 0.08, 0.86, 0.12, 50)


def _bestiary(s, rng):
    """A bestiary's page copying an old stone: on it a person calmly holding out a fish to a long dragon,
    and in the margin, written later, "惡獸" (a fiend) with an arrow at the dragon - the picture and its
    caption at odds, which is the clue."""
    s.gradient(0, 1, 222, 210)
    s.rect(0.04, 0.05, 0.96, 0.95, 238, 90, 2)
    s.poly([(0.1, 0.9), (0.1, 0.24), (0.18, 0.12), (0.56, 0.12), (0.64, 0.24), (0.64, 0.9)], 206, 70, 2)
    _dragon(s, 0.42, 0.34, 0.12, 70)
    s.person(0.2, 0.84, 0.4, 80, arm=(0.31, 0.56))
    _fish(s, 0.35, 0.56, 0.04, 150)
    for j in range(2):
        s.line([(0.14, 0.87 + j * 0.025), (0.6, 0.87 + j * 0.025)], 120, 1)
    f = kai(s.h * 0.14, True)
    s.d.text(s.P(0.75, 0.13), "惡", font=f, fill=40)
    s.d.text(s.P(0.75, 0.31), "獸", font=f, fill=40)
    s.line([(0.73, 0.3), (0.6, 0.34)], 50, 2)
    s.poly([(0.6, 0.31), (0.56, 0.345), (0.61, 0.37)], 50)
    for j in range(5):
        s.line([(0.7, 0.6 + j * 0.065), (0.92 - rng.random() * 0.07, 0.6 + j * 0.065)], 110, 1.5)


def _unsealed_altar(s, rng):
    """An old stone altar being mended outside a city: the slab a later age set over its face has been
    hoisted off and leant beside it, a great forbidding cross cut in it, and the face it hid shows a
    carved fishing boat and a person holding up a fish (the clue: what the seal said and what it covered
    don't agree)."""
    _sky_ground(s, 0.8, (228, 210), 184)
    for x, h in ((0.03, 0.16), (0.07, 0.11), (0.94, 0.14)):
        s.line([(x, 0.8), (x, 0.78)], 70, 3)
        s.oval(x, 0.8 - h * 0.55, 0.018, h * 0.5, 120)
    s.line([(0.58, 0.88), (0.71, 0.1), (0.86, 0.88)], 80, 5)
    s.line([(0.62, 0.62), (0.81, 0.62)], 80, 3)
    s.line([(0.71, 0.11), (0.71, 0.32)], 60, 1.5)
    s.rect(0.11, 0.3, 0.59, 0.37, 160, 50, 2)
    s.rect(0.14, 0.37, 0.56, 0.84, 176, 50, 2)
    s.rect(0.18, 0.41, 0.52, 0.79, 200, 80, 1.5)
    for _ in range(26):
        x = 0.18 + rng.random() * 0.34
        y = rng.choice([0.41 + rng.random() * 0.02, 0.77 + rng.random() * 0.02])
        s.disc(x, y, 0.004 + rng.random() * 0.004, 130)
    for k in range(3):
        y = 0.72 + k * 0.022
        s.line([(0.2 + j * 0.016, y + (0.006 if j % 2 else 0)) for j in range(20)], 110, 1.5)
    s.poly([(0.2, 0.62), (0.38, 0.62), (0.35, 0.69), (0.23, 0.69)], 150, 60, 2)
    s.line([(0.3, 0.62), (0.3, 0.45)], 70, 2)
    s.poly([(0.305, 0.46), (0.37, 0.56), (0.305, 0.58)], 214, 70, 1)
    s.person(0.25, 0.63, 0.1, 100)
    for k in range(4):
        s.line([(0.32 + k * 0.012, 0.66), (0.33 + k * 0.012, 0.73)], 90, 1)
    s.person(0.45, 0.78, 0.27, 120, arm=(0.41, 0.53))
    _fish(s, 0.395, 0.51, 0.03, 160)
    s.poly([(0.6, 0.86), (0.63, 0.33), (0.8, 0.35), (0.79, 0.88)], 156, 50, 2)
    s.poly([(0.635, 0.37), (0.775, 0.39), (0.765, 0.84), (0.625, 0.83)], None, 100, 1)
    for a, b in (((0.65, 0.42), (0.75, 0.79)), ((0.755, 0.43), (0.645, 0.78))):
        s.line([a, b], 55, 9)
        s.line([a, b], 120, 2)
    for _ in range(12):
        x = 0.1 + rng.random() * 0.75
        s.poly([(x, 0.9), (x + 0.012, 0.885), (x + 0.025, 0.9)], 150, 70, 1)
    s.person(0.07, 0.94, 0.24, 70, arm=(0.15, 0.62))
    s.person(0.92, 0.94, 0.3, 60, arm=(0.83, 0.72))
    s.line([(0.83, 0.72), (0.78, 0.9)], 50, 3)
    s.rect(0.48, 0.9, 0.53, 0.92, 90)
    s.line([(0.505, 0.92), (0.5, 0.96)], 80, 2)


def _carved_fish(s, fx, fy, rx, ry, fill, line=60):
    """A fish cut in stone or pressed in clay: its body an oval rx by ry (of the height), a tail behind."""
    k = s.h / s.w
    s.oval(fx, fy, rx, ry, fill, line, 1.5)
    s.poly([(fx + rx * k * 0.9, fy), (fx + rx * k * 0.9 + ry * k * 1.6, fy - ry * 1.1),
            (fx + rx * k * 0.9 + ry * k * 1.6, fy + ry * 1.1)], fill, line, 1.5)
    s.disc(fx - rx * k * 0.6, fy - ry * 0.2, max(0.004, ry * 0.15), line)


def _tally(s, x0, y0, n, step, h, fill, wedge=False):
    for i in range(n):
        x = x0 + i * step
        s.line([(x, y0), (x, y0 + h)], fill, 2.5)
        if wedge:
            s.poly([(x - step * 0.3, y0), (x + step * 0.3, y0), (x, y0 + h * 0.3)], fill)


def _altar_tablet(s, rng):
    """A riverside altar cut with two fish - one long and slim, one short and round - each with its row of
    marks, and beside it on the bank the offering tablet pressed with the same two fish and the same
    counts, a scribe checking one against the other (the clue: the carving and the books agree)."""
    _sky_ground(s, 0.6, (226, 212), 184)
    s.rect(0, 0.6, 1, 0.7, 158)
    for j in range(5):
        y = 0.62 + j * 0.018
        x = (j * 0.31) % 0.5
        s.line([(x, y), (x + 0.3, y)], 190, 1)
    for x in (0.02, 0.05, 0.94, 0.97):
        for a in (-0.02, 0.0, 0.015):
            s.line([(x, 0.72), (x + a, 0.5 + abs(a) * 3)], 90, 2)
    s.rect(0.06, 0.24, 0.47, 0.3, 150, 50, 2)
    s.rect(0.08, 0.3, 0.45, 0.9, 166, 50, 2)
    s.rect(0.11, 0.34, 0.42, 0.85, 182, 90, 1.5)
    _carved_fish(s, 0.19, 0.47, 0.12, 0.03, 150)
    _tally(s, 0.31, 0.43, 5, 0.018, 0.08, 70)
    _carved_fish(s, 0.19, 0.69, 0.065, 0.05, 150)
    _tally(s, 0.31, 0.65, 3, 0.018, 0.08, 70)
    s.line([(0.13, 0.58), (0.4, 0.58)], 120, 1)
    s.d.rounded_rectangle([s.P(0.57, 0.48), s.P(0.89, 0.9)], radius=int(s.h * 0.03), fill=176, outline=60,
                          width=int(s.h / 200))
    s.line([(0.59, 0.69), (0.87, 0.69)], 110, 1)
    _carved_fish(s, 0.635, 0.585, 0.07, 0.018, 140)
    _tally(s, 0.71, 0.55, 5, 0.026, 0.07, 60, wedge=True)
    _carved_fish(s, 0.63, 0.79, 0.04, 0.03, 140)
    _tally(s, 0.71, 0.76, 3, 0.026, 0.07, 60, wedge=True)
    s.rect(0.9, 0.86, 0.97, 0.9, 150, 60, 1)
    for j in range(4):
        s.line([(0.91 + j * 0.017, 0.86), (0.915 + j * 0.017, 0.9)], 90, 1)
    s.person(0.52, 0.94, 0.42, 80, arm=(0.43, 0.5))


def _fishbone(s, x, y, w, fill, bold=1.0):
    """A fish skeleton lying on its side: spine, ribs, a head and a tail, w wide (of the width); bold
    thickens the lines (light bones on a dark ground are lost to an engraved page's hatching otherwise)."""
    k = s.h / s.w
    s.line([(x - w / 2, y), (x + w / 2, y)], fill, 2 * bold)
    for i in range(5):
        xi = x - w / 3 + i * w / 7.5
        s.line([(xi, y - w * 0.35 / k), (xi + w * 0.04, y), (xi, y + w * 0.35 / k)], fill, 1.5 * bold)
    s.poly([(x - w / 2, y), (x - w * 0.36, y - w * 0.3 / k), (x - w * 0.36, y + w * 0.3 / k)], fill)
    s.poly([(x + w / 2, y), (x + w * 0.62, y - w * 0.3 / k), (x + w * 0.62, y + w * 0.3 / k)], None, fill, 1.5 * bold)


def _fish_plates(s, rng):
    """A potter's table by the sea, about 400 BC: three new fish plates propped on a rail, each painted with
    two kinds of sea fish (and a shell) round the little well for the sauce, and on a frame beside them a
    drawing taken from an old fish altar - the same three fish shapes, but each followed by its row of cut
    marks; a fisherman pointing from one to the other (the clue: the fish look alike, but only the altar
    counts - a plate's fish are just fish). Cut into stone, so it is drawn in big shapes and dark fills
    that survive being pecked."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 226)
    # (the sea behind: its edge, a few waves and a boat)
    s.line([(0, 0.16), (1, 0.16)], 60, 2)
    for j in range(5):
        x = 0.03 + j * 0.1
        s.line([(x, 0.215), (x + 0.025, 0.19), (x + 0.05, 0.215)], 90, 1.5)
    _ship(s, 0.3, 0.15, 0.1, "ancient", 70)
    s.rect(0, 0.74, 1, 1, 204)
    # (the fisherman behind the table, pointing from the plates to the drawing)
    s.person(0.94, 0.97, 0.62, 62, arm=(0.845, 0.34))
    # (the drawing of the altar, hung on a frame that stands on the table)
    for x in (0.555, 0.875):
        s.line([(x, 0.05), (x, 0.74)], 50, 4)
    s.line([(0.54, 0.06), (0.89, 0.06)], 50, 4)
    s.rect(0.57, 0.08, 0.86, 0.7, 244, 40, 2)
    s.rect(0.6, 0.2, 0.83, 0.6, 232, 40, 2.5)
    s.rect(0.588, 0.16, 0.842, 0.205, 214, 40, 2)
    s.rect(0.59, 0.6, 0.84, 0.635, 214, 40, 2)
    s.rect(0.58, 0.635, 0.85, 0.67, 214, 40, 2)
    for x, y0, y1 in ((0.615, 0.2, 0.24), (0.81, 0.53, 0.6), (0.79, 0.2, 0.235)):
        s.line([(x, y0), (x + 0.008, (y0 + y1) / 2), (x, y1)], 90, 1.5)
    kinds = ((0.08, 0.019), (0.064, 0.027), (0.05, 0.038))
    for i, (rx, ry) in enumerate(kinds):
        y = 0.28 + i * 0.12
        _carved_fish(s, 0.64, y, rx, ry, 80, line=40)
        for j in range(5 - i):
            x = 0.7 + j * 0.022
            s.line([(x, y - 0.035), (x, y + 0.035)], 40, 4)
    # (the table, and the rail the plates lean on)
    s.poly([(0.02, 0.72), (0.98, 0.72), (1.0, 0.8), (0.0, 0.8)], 156, 40, 2.5)
    for y in (0.745, 0.775):
        s.line([(0.03, y), (0.3, y + 0.004), (0.62, y - 0.003), (0.97, y)], 90, 1.5)
    for x in (0.05, 0.5, 0.95):
        s.line([(x, 0.8), (x, 0.99)], 40, 6)
    s.rect(0.02, 0.66, 0.52, 0.72, 150, 40, 1.5)
    # (the plates: fish round the well, a shell, and no marks)
    for i, cx in enumerate((0.095, 0.275, 0.455)):
        cy, r = 0.46, 0.2
        s.disc(cx, cy, r, 238, 40, 2.5)
        s.disc(cx, cy, r * 0.86, None, 80, 1.5)
        s.disc(cx, cy, 0.05, 110, 40, 1.5)
        a, b = kinds[i], kinds[(i + 1) % 3]
        _carved_fish(s, cx - 0.008, cy - 0.1, a[0], a[1], 80, line=40)
        _carved_fish(s, cx - 0.008, cy + 0.1, b[0], b[1], 80, line=40)
        if i != 1:
            sx, sy = cx + 0.047 * (1 if i == 0 else -1), cy + 0.025
            arc = [(sx + 0.045 * k * math.cos(t), sy - 0.055 * math.sin(t)) for t in np.linspace(0.25, math.pi - 0.25, 7)]
            s.poly([(sx, sy)] + arc, 186, 40, 2)
            for x, y in arc[1:-1]:
                s.line([(sx, sy), (x, y)], 40, 2)


def _strata_dig(s, rng):
    """An 1890s dig cut beside a half-buried altar carved with a fish: the trench wall shows its layers -
    fish bones in the deepest, potsherds above, grain in the upper - each tagged with its number, a
    worker brushing the face; on the table beside it the finds kept in three trays numbered to match and
    the hand-drawn section of the layers on an easel, a scholar pointing at it (the clue: the offerings
    changed over the years, fish below and grain above - though bones and grain may just be the leavings
    of ordinary meals). Drawn in strong lights and darks so it survives the engraved page."""
    s.gradient(0, 0.3, 230, 214)
    for j in range(9):
        x = 0.62 + j * 0.045
        s.oval(x, 0.28, 0.04, 0.035, 150 - (j % 3) * 15)
    s.rect(0, 0.3, 1, 1, 186)
    s.rect(0, 0.3, 1, 0.34, 150, 60, 1)
    for j in range(30):
        x = j / 30
        s.line([(x, 0.3), (x + 0.008, 0.285)], 90, 1)
    # (the trench wall in section: four layers, finds in each, a numbered tag on each)
    bands = ((0.34, 0.46, 200), (0.46, 0.58, 140), (0.58, 0.72, 214), (0.72, 0.88, 92))
    for y0, y1, tone in bands:
        s.rect(0.04, y0, 0.62, y1, tone)
    for y in (0.46, 0.58, 0.72, 0.88):
        s.line([(0.04 + j * 0.0725, y + (0.008 if j % 2 else -0.006)) for j in range(9)], 40, 2)
    s.rect(0.04, 0.88, 0.62, 0.93, 128, 40, 1.5)
    s.rect(0.04, 0.34, 0.62, 0.88, None, 40, 2)
    for i in range(14):
        x, y = 0.34 + (i * 0.37) % 0.22, 0.48 + (i * 0.31) % 0.08
        s.oval(x, y, 0.006, 0.01, 40)
    for x, y in ((0.36, 0.62), (0.48, 0.67), (0.53, 0.6)):
        s.poly([(x, y), (x + 0.03, y - 0.012), (x + 0.045, y + 0.005), (x + 0.012, y + 0.02)], 60)
    _fishbone(s, 0.47, 0.645, 0.05, 60)
    for x, y in ((0.36, 0.77), (0.5, 0.8), (0.42, 0.84), (0.55, 0.755)):
        _fishbone(s, x, y, 0.06, 236, bold=2.2)
    f = kai(s.h * 0.036, True)
    for name, y in (("一", 0.5), ("二", 0.63), ("三", 0.78)):
        s.rect(0.54, y, 0.575, y + 0.05, 246, 40, 1.5)
        s.d.text(s.P(0.545, y + 0.004), name, font=f, fill=30)
    # (the altar, its top above ground and its foot down through the layers)
    s.rect(0.09, 0.2, 0.29, 0.68, 222, 40, 2)
    s.rect(0.075, 0.18, 0.305, 0.215, 196, 40, 1.5)
    _carved_fish(s, 0.165, 0.265, 0.06, 0.02, 196, line=40)
    s.line([(0.09, 0.34), (0.29, 0.34)], 120, 1)
    s.person(0.33, 0.88, 0.3, 50, arm=(0.38, 0.66))
    s.line([(0.38, 0.66), (0.395, 0.645)], 40, 4)
    # (the table: three trays numbered like the tags, the drawn section on an easel, the scholar)
    s.line([(0.78, 0.5), (0.74, 0.6)], 60, 2)
    s.line([(0.9, 0.5), (0.94, 0.6)], 60, 2)
    s.rect(0.72, 0.16, 0.96, 0.5, 246, 40, 2)
    for j, tone in enumerate((210, 160, 222, 110)):
        y = 0.2 + j * 0.07
        s.rect(0.78, y, 0.94, y + 0.07, tone, 60, 1)
    s.rect(0.74, 0.17, 0.78, 0.36, 230, 40, 1.5)
    for name, y in (("一", 0.27), ("二", 0.34), ("三", 0.41)):
        s.d.text(s.P(0.948, y), name, font=kai(s.h * 0.028, True), fill=40)
    s.rect(0.68, 0.6, 0.98, 0.64, 150, 40, 1.5)
    for x in (0.7, 0.96):
        s.line([(x, 0.64), (x, 0.92)], 50, 3)
    for i, (x0, name) in enumerate(((0.69, "一"), (0.79, "二"), (0.89, "三"))):
        s.rect(x0, 0.545, x0 + 0.08, 0.6, 240, 40, 1.5)
        if i == 0:
            for j in range(7):
                s.oval(x0 + 0.012 + j * 0.009, 0.575 + (j % 2) * 0.008, 0.005, 0.008, 40)
        elif i == 1:
            s.poly([(x0 + 0.015, 0.57), (x0 + 0.04, 0.562), (x0 + 0.05, 0.578), (x0 + 0.022, 0.588)], 60)
        else:
            _fishbone(s, x0 + 0.04, 0.573, 0.05, 40)
        s.rect(x0 + 0.025, 0.645, x0 + 0.055, 0.69, 246, 40, 1.5)
        s.d.text(s.P(x0 + 0.028, 0.647), name, font=f, fill=30)
    s.person(0.655, 0.95, 0.42, 60, arm=(0.75, 0.38))


def _alley_altar(s, rng):
    """A narrow paved lane between houses of different ages - an old stone house with small windows on
    one side, a later brick row with tall windows on the other - and down at its end a low stone altar
    carved with fish, a bricked-up arch behind it where its way to the water once ran; two surveyors in
    front hold open an old street map whose dotted path goes straight through that wall (the clue: the
    town grew round the altar and closed its road - history, not a time slip)."""
    s.gradient(0, 0.3, 226, 212)
    s.poly([(0.0, 1.0), (0.3, 0.66), (0.7, 0.66), (1.0, 1.0)], 176)
    for k in range(7):
        y = 0.68 + k * k * 0.007
        d = (y - 0.66) / 0.34 * 0.3
        s.line([(0.3 - d, y), (0.7 + d, y)], 150, 1)
    for k in range(7):
        u = k / 6
        s.line([(0.3 + u * 0.4, 0.66), (u, 1.0)], 158, 1)
    # (left: an old stone house with small windows; right: a later brick row with tall ones)
    s.poly([(0.0, 0.0), (0.3, 0.14), (0.3, 0.66), (0.0, 1.0)], 168, 60, 2)
    for j in range(6):
        s.line([(0.0, 0.12 + j * 0.15), (0.3, 0.22 + j * 0.08)], 140, 1)
    for x, y in ((0.08, 0.36), (0.2, 0.38)):
        s.poly([(x, y), (x + 0.05, y + 0.02), (x + 0.05, y + 0.12), (x, y + 0.12)], 80, 50, 1)
    s.poly([(1.0, 0.0), (0.7, 0.12), (0.7, 0.66), (1.0, 1.0)], 146, 60, 2)
    for j in range(16):
        s.line([(1.0, 0.04 + j * 0.06), (0.7, 0.15 + j * 0.03)], 128, 1)
    for x in (0.76, 0.88):
        s.poly([(x, 0.2 - (x - 0.7) * 0.3), (x + 0.06, 0.18 - (x - 0.7) * 0.3), (x + 0.06, 0.56), (x, 0.54)], 70, 40, 1)
    # (the end wall, its bricked-up arch, and the low altar carved with two fish)
    s.rect(0.3, 0.14, 0.7, 0.66, 188, 60, 1.5)
    s.poly([(0.4, 0.66), (0.4, 0.3), (0.5, 0.2), (0.6, 0.3), (0.6, 0.66)], 158, 60, 2)
    for j in range(10):
        y = 0.3 + j * 0.035
        s.line([(0.405, y), (0.595, y)], 128, 1)
        for i in range(4):
            x = 0.42 + i * 0.05 + (0.025 if j % 2 else 0)
            if x < 0.595:
                s.line([(x, y), (x, y + 0.035)], 128, 1)
    s.rect(0.34, 0.47, 0.66, 0.505, 172, 50, 1.5)
    s.rect(0.36, 0.505, 0.64, 0.67, 200, 50, 2)
    k = s.h / s.w
    for x, rx, ry in ((0.44, 0.06, 0.018), (0.565, 0.04, 0.026)):
        s.oval(x, 0.585, rx, ry, 160, 50, 1.5)
        s.poly([(x + rx * k * 0.9, 0.585), (x + rx * k * 0.9 + ry * k * 1.5, 0.585 - ry * 1.1),
                (x + rx * k * 0.9 + ry * k * 1.5, 0.585 + ry * 1.1)], 160, 50, 1.5)
        s.disc(x - rx * k * 0.6, 0.58, 0.004, 50)
    # (the surveyors and their old map, a dotted path where the wall now stands)
    s.person(0.14, 0.99, 0.32, 60, arm=(0.2, 0.78))
    s.poly([(0.18, 0.74), (0.42, 0.74), (0.41, 0.88), (0.19, 0.88)], 242, 60, 1.5)
    for j in range(3):
        s.line([(0.2, 0.77 + j * 0.035), (0.4, 0.77 + j * 0.035)], 160, 1)
    for j in range(3):
        s.line([(0.25 + j * 0.06, 0.75), (0.25 + j * 0.06, 0.87)], 170, 1)
    for k2 in range(6):
        y = 0.75 + k2 * 0.022
        s.line([(0.31, y), (0.31, y + 0.011)], 40, 2.5)
    s.disc(0.31, 0.8, 0.012, None, 40, 2)
    s.person(0.84, 0.99, 0.32, 70, arm=(0.79, 0.76))
    s.line([(0.78, 0.99), (0.79, 0.68)], 60, 2)
    for j in range(5):
        y = 0.7 + j * 0.055
        s.line([(0.776, y), (0.8, y)], 40 if j % 2 else 230, 4)


def _road_channel(s, rng):
    """A 1930s riverside town digging up its street: lived-in houses behind (curtains, a window box,
    washing on a line), barriers round the pit, and in it an old stone channel running across and,
    beside it, a low altar cut with fish; a worker with a shovel, and in front a surveyor holding the
    early river map open - its river runs where the street is now, the altar marked on its bank (the clue:
    the altar once stood by the water, and the channel is what is left of the way to it). History, not
    a time slip."""
    # (the houses kept low and the pit, altar and map large and strongly lit or dark, so they still read
    # once the page screens the picture into halftone dots)
    s.gradient(0, 0.1, 226, 214)
    tones = (150, 186, 162, 194, 156)
    for i, x0 in enumerate((0.0, 0.2, 0.41, 0.6, 0.8)):
        top = 0.07 + (i % 2) * 0.03
        s.rect(x0, top, x0 + 0.2, 0.4, tones[i], 60, 1.5)
        if tones[i] < 170:
            for j in range(8):
                y = top + 0.03 + j * 0.035
                s.line([(x0, y), (x0 + 0.2, y)], tones[i] - 18, 1)
        s.rect(x0 + 0.13, top - 0.04, x0 + 0.16, top, 120, 60, 1)
        for c in range(2):
            wx = x0 + 0.03 + c * 0.09
            for r in range(2):
                wy = top + 0.04 + r * 0.14
                s.rect(wx, wy, wx + 0.06, wy + 0.09, 228, 60, 1)
                s.poly([(wx, wy), (wx + 0.022, wy), (wx + 0.012, wy + 0.09), (wx, wy + 0.09)], 196)
                s.poly([(wx + 0.06, wy), (wx + 0.038, wy), (wx + 0.048, wy + 0.09), (wx + 0.06, wy + 0.09)], 196)
    s.rect(0.44, 0.3, 0.52, 0.32, 130, 60, 1)
    for x in (0.45, 0.47, 0.49, 0.51):
        s.disc(x, 0.29, 0.011, 110)
    s.line([(0.16, 0.17), (0.3, 0.2), (0.44, 0.17)], 70, 1)
    for x, w in ((0.2, 0.03), (0.26, 0.04), (0.34, 0.025), (0.39, 0.03)):
        y = 0.17 + 0.03 * (1 - abs(x - 0.3) / 0.14)
        s.rect(x, y, x + w, y + 0.045, 236, 80, 1)
    s.rect(0, 0.4, 1, 0.44, 200, 70, 1)
    s.rect(0, 0.44, 1, 1, 176)
    # (the pit, its paving broken at the rim; the stone channel across it; the altar by the channel)
    s.poly([(0.16, 0.48), (0.86, 0.48), (0.94, 0.86), (0.08, 0.86)], 92, 40, 2)
    for j in range(15):
        x = 0.16 + j * 0.047
        s.rect(x, 0.465, x + 0.04, 0.49, 196, 70, 1)
    s.poly([(0.11, 0.64), (0.9, 0.64), (0.905, 0.68), (0.105, 0.68)], 208, 40, 1.5)
    s.poly([(0.095, 0.76), (0.92, 0.76), (0.925, 0.8), (0.09, 0.8)], 208, 40, 1.5)
    s.poly([(0.105, 0.68), (0.905, 0.68), (0.92, 0.76), (0.095, 0.76)], 58)
    for j in range(17):
        x = 0.13 + j * 0.046
        s.line([(x, 0.64), (x, 0.68)], 110, 1.5)
        s.line([(x + 0.02, 0.76), (x + 0.02, 0.8)], 110, 1.5)
    for j in range(3):
        y = 0.7 + j * 0.018
        s.line([(0.18 + j * 0.05, y), (0.34 + j * 0.05, y)], 150, 1.5)
        s.line([(0.6 + j * 0.03, y), (0.74 + j * 0.03, y)], 150, 1.5)
    s.rect(0.53, 0.5, 0.77, 0.64, 222, 40, 2)
    s.rect(0.515, 0.48, 0.785, 0.505, 196, 40, 1.5)
    _carved_fish(s, 0.59, 0.545, 0.07, 0.022, 198, line=40)
    _carved_fish(s, 0.595, 0.6, 0.045, 0.028, 198, line=40)
    s.person(0.28, 0.86, 0.3, 50, arm=(0.35, 0.68))
    s.line([(0.35, 0.66), (0.37, 0.83)], 40, 3)
    s.poly([(0.355, 0.82), (0.39, 0.82), (0.385, 0.86), (0.36, 0.86)], 40)
    for x0 in (0.02, 0.88):
        s.line([(x0, 0.56), (x0 + 0.02, 0.48)], 60, 2)
        s.line([(x0 + 0.1, 0.56), (x0 + 0.08, 0.48)], 60, 2)
        s.rect(x0, 0.48, x0 + 0.1, 0.5, 240, 60, 1)
        for j in range(3):
            s.poly([(x0 + 0.01 + j * 0.03, 0.48), (x0 + 0.025 + j * 0.03, 0.48), (x0 + 0.015 + j * 0.03, 0.5),
                    (x0 + j * 0.03, 0.5)], 50)
    s.poly([(0.0, 0.7), (0.03, 0.6), (0.08, 0.62), (0.11, 0.72)], 140, 70, 1)
    s.person(0.96, 0.44, 0.18, 100)
    # (the surveyor and the old river map: its river runs where the street is now, the altar on its bank)
    s.d.rounded_rectangle([s.P(0.28, 0.865), s.P(0.7, 0.995)], radius=int(s.h * 0.01), fill=246, outline=40,
                          width=int(s.h / 200))
    for x in (0.28, 0.7):
        s.oval(x, 0.93, 0.014, 0.065, 214, 40, 1)
    pts = [(0.3, 0.965), (0.36, 0.93), (0.43, 0.955), (0.5, 0.915), (0.58, 0.94), (0.68, 0.9)]
    s.line(pts, 40, 2.5)
    s.line([(x, y + 0.035) for x, y in pts], 40, 2.5)
    for j in range(5):
        x = 0.32 + j * 0.08
        s.line([(x, 0.875), (x, 0.99)], 175, 1)
    s.rect(0.49, 0.888, 0.515, 0.908, 30)
    s.person(0.78, 0.995, 0.32, 50, arm=(0.66, 0.93))


def _stone_return(s, rng):
    """A river valley in the mountains in 1905: the old stone altar with a fish carved on its face, and on it
    again the faintly glowing stone the collection had crated away, two old chisel marks on its side; the
    museum's man holds up the photograph taken before it was crated - the same stone, the same two marks -
    beside a villager who points at it; behind, the stone steps climbing to the mountain road (the clue:
    the stone came back to where it belonged with no one seeing how - the museum still files it as a
    theft). Laid out for the newspaper's wide, low frame, the marks drawn bold so the halftone keeps
    them."""
    k = s.h / s.w
    _sky_ground(s, 0.72, (222, 204), 176)
    _mountains(s, 0.72, 150, rng, 4, 0.34)
    for j in range(4):
        y = 0.76 + j * 0.055
        s.line([(0, y), (1, y + 0.015)], 158, 1.5)
    # (the stone steps up to the mountain road)
    for j in range(6):
        x0 = 0.76 + j * 0.035
        y0 = 0.86 - j * 0.075
        s.rect(x0, y0 - 0.075, 1.0, y0, 196 - j * 6, 40, 1.5)
    s.line([(0.96, 0.41), (1.0, 0.38)], 60, 4)
    # (the altar: a dressed block, a slab on top, a fish carved on its face)
    s.rect(0.2, 0.62, 0.46, 0.88, 168, 30, 2.5)
    s.rect(0.18, 0.58, 0.48, 0.63, 140, 30, 2.5)
    _carved_fish(s, 0.31, 0.75, 0.07, 0.04, 196, 30)
    # (the glowing stone back on it, two old chisel marks on its side)
    _glowstone(s, 0.33, 0.58, 0.27, rng, tone=200)
    for dx in (0.0, 0.018):
        s.line([(0.345 + dx, 0.42), (0.36 + dx, 0.5)], 15, 5)
    # (the museum's man holding up the photograph taken before it was crated)
    s.rect(0.5, 0.26, 0.61, 0.5, 248, 30, 2.5)
    s.rect(0.51, 0.28, 0.6, 0.45, 150)
    s.poly([(0.535, 0.44), (0.533, 0.36), (0.548, 0.3), (0.568, 0.31), (0.578, 0.38), (0.575, 0.44)], 220, 30, 1.5)
    for dx in (0.0, 0.01):
        s.line([(0.56 + dx, 0.33), (0.567 + dx, 0.39)], 15, 3.5)
    s.person(0.66, 0.96, 0.56, 60, hat="top", arm=(0.605, 0.44))
    # (a villager pointing at the stone)
    s.person(0.1, 0.96, 0.48, 80, arm=(0.24, 0.5))


def ty_altar(s, era, rng, note=""):
    if "鑿痕" in note:
        # (the crated stone found back on its altar, matched to its photograph - the picture is the clue)
        _stone_return(s, rng)
        return
    if "陶盤" in note:
        # (painted fish plates beside a drawing of the altar: alike fish, but only the altar's are counted -
        # the picture is the clue)
        _fish_plates(s, rng)
        return
    if "地層" in note or "出土" in note:
        # (the trench beside the altar, fish bones below and grain above, the finds kept by layer - the
        # picture is the clue)
        _strata_dig(s, rng)
        return
    if "石渠" in note or "施工" in note:
        # (the street dug up on an old channel and the altar beside it - the picture is the clue)
        _road_channel(s, rng)
        return
    if "惡獸" in note:
        _bestiary(s, rng)
        return
    if "巷" in note or "街圖" in note:
        # (the altar the town grew round, its road walled up - the picture is the clue)
        _alley_altar(s, rng)
        return
    if "泥板" in note and "魚" in note:
        # (the carved fish and the tablet that counts the same - the picture is the clue)
        _altar_tablet(s, rng)
        return
    if "封石" in note:
        # (the slab that sealed it beside it, and the fishing scene it hid - the picture is the clue)
        _unsealed_altar(s, rng)
        return
    _sky_ground(s, 0.76, (226, 206), 176)
    s.poly([(0.56, 0.8), (0.56, 0.24), (0.62, 0.14), (0.72, 0.14), (0.78, 0.24), (0.78, 0.8)], 150, 50, 2)
    _dragon(s, 0.67, 0.3, 0.06, 80)
    for j in range(3):
        y = 0.45 + j * 0.08
        s.line([(0.59, y), (0.75, y)], 90, 1)
    s.person(0.62, 0.72, 0.12, 90)
    s.person(0.72, 0.72, 0.12, 90)
    s.rect(0.24, 0.66, 0.46, 0.8, 140, 50, 2)
    _glowstone(s, 0.35, 0.66, 0.2, rng)
    for x in (0.27, 0.43):
        s.oval(x, 0.64, 0.02, 0.012, 230, 60, 1)
    for _ in range(3):
        s.person(0.08 + rng.random() * 0.12, 0.92, 0.2, 60)


def ty_mine(s, era, rng):
    s.gradient(0, 0.5, 220, 206)
    s.poly([(0, 0.25), (0.35, 0.15), (0.7, 0.3), (1, 0.22), (1, 1), (0, 1)], 140)
    s.oval(0.4, 0.62, 0.22, 0.22, 25, 70, 4)
    s.rect(0.32, 0.62, 0.48, 0.9, 25)
    for x in (0.31, 0.49):
        s.line([(x, 0.5), (x, 0.92)], 90, 4)
    s.line([(0.3, 0.5), (0.5, 0.5)], 90, 4)
    s.line([(0.4, 0.9), (0.95, 0.98)], 60, 3)
    s.line([(0.42, 0.86), (0.97, 0.93)], 60, 3)
    s.poly([(0.6, 0.83), (0.76, 0.85), (0.74, 0.92), (0.62, 0.9)], 90, 40, 2)
    _glowstone(s, 0.68, 0.84, 0.07, rng)
    s.person(0.85, 0.94, 0.26, 55)


def _site_charts(s, rng):
    """Readings round the old stones kept where they stood beside the ones on the network: the old ones'
    lines mostly flat, one of them not; the networked ones' all wandering (the clue, with its exception)."""
    s.gradient(0, 1, 238, 228)
    f = serif(s.h * 0.085, 900)
    for col, (x0, label) in enumerate(((0.05, "原址古石"), (0.53, "連網渡石"))):
        s.d.text(s.P(x0, 0.03), label, font=f, fill=40)
        for k in range(4):
            y0 = 0.17 + k * 0.205
            s.rect(x0, y0, x0 + 0.42, y0 + 0.17, 252, 70, 1.5)
            s.line([(x0 + 0.02, y0 + 0.085), (x0 + 0.4, y0 + 0.085)], 205, 1)
            wild = col == 1 or k == 2
            pts = [(x0 + 0.02 + t * 0.38, y0 + 0.085 + (math.sin(t * (11 + k * 3) + k) * 0.05 + (t - 0.5) * 0.05 * (k % 2) if wild
                                                       else math.sin(t * 30 + k) * 0.004)) for t in np.linspace(0, 1, 40)]
            s.line(pts, 30, 2)


def ty_lab(s, era, rng, note=""):
    # (a picture that's itself the clue: the old stones' readings beside the networked ones')
    if "曲線" in note and "古" in note:
        _site_charts(s, rng)
        return
    if era in ("modern", "future"):
        sc_vault(s, rng)
        return
    s.gradient(0, 0.75, 212, 198)
    s.rect(0, 0.75, 1, 1, 160)
    s.rect(0.1, 0.55, 0.9, 0.6, 120, 50, 2)
    for x in (0.12, 0.88):
        s.line([(x, 0.6), (x, 0.95)], 60, 3)
    for j in range(5):
        x = 0.2 + j * 0.12
        s.oval(x, 0.5, 0.035, 0.05, 230, 60, 1)
        s.rect(x - 0.008, 0.38, x + 0.008, 0.46, 230, 60, 1)
    _glowstone(s, 0.8, 0.55, 0.12, rng)
    for j in range(3):
        s.rect(0.05 + j * 0.06, 0.1, 0.1 + j * 0.06, 0.4, 150 - j * 20, 50, 1)
    s.person(0.6, 0.95, 0.4, 60)


def ty_factory(s, era, rng):
    if era == "industrial" or era == "early":
        sc_steam(s, rng)
        return
    _sky_ground(s, 0.78)
    for j in range(5):
        x = 0.08 + j * 0.17
        s.poly([(x, 0.78), (x, 0.52), (x + 0.08, 0.42), (x + 0.08, 0.52), (x + 0.16, 0.42), (x + 0.16, 0.78)], 150, 60, 1)
    for x in (0.2, 0.7):
        s.rect(x, 0.15, x + 0.03, 0.5, 130, 60, 1)
        s.cloud(x + 0.015, 0.1, 0.06, 200, rng)
    s.rect(0, 0.82, 1, 0.86, 120)


def _workshop(s, rng):
    s.gradient(0, 0.78, 214, 200)
    s.rect(0, 0.78, 1, 1, 168)
    s.rect(0.1, 0.62, 0.36, 0.8, 120, 50, 2)
    s.rect(0.12, 0.64, 0.34, 0.68, 200)
    s.person(0.3, 0.86, 0.36, 60, arm=(0.24, 0.66))
    for j in range(2):
        y = 0.2 + j * 0.2
        s.line([(0.45, y), (0.95, y)], 80, 2)
        for i in range(6):
            x = 0.48 + i * 0.08
            s.rect(x, y + 0.01, x + 0.06, y + 0.14, 240, 80, 1)
    for x in (0.45, 0.95):
        s.line([(x, 0.15), (x, 0.8)], 80, 3)


def _clockwork(s, rng):
    """A maker's bench: a great clock's gears and its face, a lamp beside it."""
    s.gradient(0, 0.78, 214, 200)
    s.rect(0, 0.78, 1, 1, 160)
    s.rect(0.08, 0.7, 0.92, 0.76, 120, 50, 2)
    for x in (0.1, 0.9):
        s.line([(x, 0.76), (x, 0.98)], 60, 3)
    for (fx, fy, r, teeth) in [(0.36, 0.42, 0.2, 24), (0.56, 0.36, 0.12, 16), (0.52, 0.58, 0.09, 12)]:
        s.disc(fx, fy, r, 170, 50, 2)
        k = s.h / s.w
        for t in range(teeth):
            a = t * math.tau / teeth
            s.line([(fx + math.cos(a) * r * k, fy + math.sin(a) * r), (fx + math.cos(a) * r * 1.12 * k, fy + math.sin(a) * r * 1.12)], 50, 3)
        s.disc(fx, fy, r * 0.2, 90)
    _clock(s, 0.75, 0.4, 0.16, 10, 10)
    s.rect(0.7, 0.56, 0.8, 0.7, 140, 50, 2)


def ty_invention(s, era, rng, note=""):
    # (what the description names first: a clock, a press, paper; else what its era would have)
    if any(w in note for w in ("時計", "鐘", "錶")):
        _clockwork(s, rng)
    elif "印刷" in note or "活字" in note:
        sc_press(s, rng)
    elif "紙" in note or era in ("ancient", "medieval"):
        _workshop(s, rng)
    elif era == "early":
        sc_press(s, rng)
    elif era == "industrial":
        sc_steam(s, rng)
    else:
        sc_web(s, rng)


def _station_queue(s, rng):
    """Outside a stone-transfer station: on its wall the old poster for the year-end family trips, faded
    now - "今天出發 今天回家" - and below it a table with the paper waiting list, numbered lines in the order
    people signed; travellers with cases and bags in a line, and at the kerb a mended van taking passengers
    and goods (the clue: the transfers stopped, so people queue by number for an ordinary ride home). People
    still going about it - not a ruin."""
    s.gradient(0, 0.7, 226, 212)
    s.rect(0, 0.7, 1, 1, 170)
    s.rect(0.0, 0.08, 0.62, 0.7, 196, 60, 2)
    s.rect(0.0, 0.04, 0.64, 0.1, 150, 50, 1.5)
    s.rect(0.44, 0.3, 0.6, 0.7, 120, 50, 1.5)
    s.line([(0.52, 0.3), (0.52, 0.7)], 90, 1.5)
    s.rect(0.04, 0.14, 0.38, 0.46, 228, 120, 1.5)
    s.disc(0.12, 0.25, 0.05, 236, 150, 1)
    for x in (0.2, 0.26):
        s.person(x, 0.33, 0.12, 175)
    s.line([(0.215, 0.255), (0.245, 0.255)], 175, 2)
    f = kai(s.h * 0.055, True)
    s.d.text(s.P(0.075, 0.37), "今天出發", font=f, fill=150)
    s.d.text(s.P(0.205, 0.37), "今天回家", font=f, fill=150)
    for x in (0.08, 0.34):
        s.line([(x, 0.44), (x - 0.01, 0.47)], 150, 1)
    s.person(0.3, 0.66, 0.15, 80, arm=(0.27, 0.6))
    s.rect(0.08, 0.6, 0.38, 0.63, 140, 60, 1)
    for x in (0.1, 0.36):
        s.line([(x, 0.63), (x, 0.74)], 70, 2)
    s.poly([(0.11, 0.6), (0.19, 0.575), (0.27, 0.6)], 248, 60, 1)
    s.line([(0.19, 0.575), (0.19, 0.6)], 100, 1)
    fn = serif(s.h * 0.035, 800)
    s.d.text(s.P(0.11, 0.525), "1 2 3 4 …", font=fn, fill=40)
    for i, x in enumerate((0.42, 0.5, 0.58)):
        s.person(x, 0.92, 0.3, 60 + i * 12)
        if i != 1:
            s.rect(x + 0.025, 0.84, x + 0.065, 0.92, 120, 50, 1)
            s.line([(x + 0.035, 0.84), (x + 0.055, 0.84)], 50, 2)
        else:
            s.rect(x - 0.06, 0.8, x - 0.02, 0.87, 210, 60, 1)
    s.rect(0.66, 0.5, 0.98, 0.84, 158, 50, 2)
    s.rect(0.66, 0.5, 0.76, 0.66, 210, 60, 1)
    for x in (0.79, 0.86, 0.93):
        s.rect(x, 0.55, x + 0.05, 0.62, 205, 60, 1)
    for x0, y0 in ((0.8, 0.66), (0.9, 0.7)):
        s.rect(x0, y0, x0 + 0.06, y0 + 0.06, 196, 70, 1)
    for x in (0.72, 0.9):
        s.disc(x, 0.85, 0.045, 60)
        s.disc(x, 0.85, 0.018, 180)
    s.rect(0.6, 0.66, 0.66, 0.7, 120, 50, 1)
    s.person(0.63, 0.9, 0.26, 70, arm=(0.66, 0.68))


def ty_transport(s, era, rng, note=""):
    # (what the description names first: a plane, a ship, a train; else what its era would have)
    if "候車名冊" in note or ("名冊" in note and "海報" in note):
        # (the waiting list by number under the old family-trip poster - the picture is the clue)
        _station_queue(s, rng)
        return
    if "飛" in note or (era in ("modern", "future") and not any(w in note for w in ("船", "艦", "火車", "鐵路", "列車"))):
        sc_plane(s, rng)
        return
    if "船" in note or "艦" in note:
        ty_harbor(s, era, rng)
        return
    if any(w in note for w in ("火車", "鐵路", "列車")) or era == "industrial":
        sc_train(s, rng)
        return
    _sky_ground(s, 0.72)
    s.line([(0, 0.86), (1, 0.84)], 150, 20)
    s.rect(0.45, 0.62, 0.75, 0.8, 140, 50, 2)
    for x in (0.5, 0.7):
        s.disc(x, 0.82, 0.07, None, 50, 3)
    s.oval(0.3, 0.72, 0.1, 0.05, 90)
    s.disc(0.22, 0.64, 0.03, 90)
    for x in (0.26, 0.34):
        s.line([(x, 0.74), (x, 0.86)], 90, 3)
    s.line([(0.38, 0.72), (0.45, 0.7)], 60, 2)


def ty_sky(s, era, rng):
    s.gradient(0, 1, 50, 30)
    for _ in range(90):
        s.disc(rng.random(), rng.random() * 0.7, 0.002 + rng.random() * 0.004, 200 + int(rng.random() * 55))
    if rng.random() < 0.5:
        s.glow(0.6, 0.3, 0.3, 200)
        s.disc(0.6, 0.3, 0.1, 15)
    else:
        s.disc(0.7, 0.22, 0.03, 250)
        s.poly([(0.69, 0.2), (0.3, 0.05), (0.28, 0.12), (0.69, 0.24)], 170)
    s.poly([(0, 0.85), (0.3, 0.75), (0.6, 0.82), (1, 0.78), (1, 1), (0, 1)], 20)
    for j in range(4):
        s.person(0.35 + j * 0.05, 0.83, 0.12, 10)


def ty_disaster(s, era, rng, note=""):
    _sky_ground(s, 0.7, (200, 175), 150)
    if "火山" in note:
        s.poly([(0.2, 0.7), (0.45, 0.25), (0.55, 0.25), (0.8, 0.7)], 90)
        for j in range(5):
            s.cloud(0.5 + (rng.random() - 0.5) * 0.1, 0.18 - j * 0.03, 0.08 + j * 0.02, 120 + j * 15, rng)
    elif "地震" in note:
        _buildings(s, era, 0.7, rng, tone=150, tall=0.35)
        s.line([(0.1, 0.9), (0.3, 0.8), (0.45, 0.88), (0.6, 0.76), (0.9, 0.86)], 30, 4)
    else:
        _buildings(s, era, 0.74, rng, tone=150, tall=0.3)
        s.rect(0, 0.72, 1, 1, 130)
        for j in range(8):
            y = 0.74 + j * 0.03
            s.line([(0, y), (0.3, y - 0.01), (0.6, y + 0.01), (1, y)], 175, 2)


def _clinic_notices(s, rng):
    """A small village clinic: by its door the stone-transfer timetable, a grid of daily arrivals, with
    the round-clinic notice pinned over most of it; inside, a bench, a desk with the residents' register
    open, and the record folders standing in the order patients last came, numbered 1, 2, 3... rather than
    filed by date (the clue: the dates could no longer be trusted, so they kept the order things
    happened). People still waiting to be seen - not a ruin."""
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.76, 1, 1, 176)
    s.rect(0.04, 0.06, 0.3, 0.76, 196, 70, 2)
    s.rect(0.07, 0.1, 0.27, 0.72, 150, 60, 1)
    s.line([(0.25, 0.42), (0.25, 0.46)], 60, 3)
    f = serif(s.h * 0.042, 800)
    k = kai(s.h * 0.05, True)
    s.rect(0.33, 0.08, 0.62, 0.62, 240, 70, 1.5)
    s.d.text(s.P(0.345, 0.095), "渡石接駁", font=f, fill=50)
    for r in range(8):
        y = 0.17 + r * 0.055
        s.line([(0.34, y), (0.61, y)], 150, 1)
    for x in (0.42, 0.5):
        s.line([(x, 0.17), (x, 0.6)], 150, 1)
    for r in range(7):
        y = 0.185 + r * 0.055
        for x in (0.355, 0.435, 0.515):
            s.line([(x, y), (x + 0.05, y)], 110, 2)
    a, b, c, d = (0.39, 0.15), (0.64, 0.17), (0.63, 0.58), (0.38, 0.56)
    s.poly([a, b, c, d], 250, 60, 1.5)
    s.d.text(s.P(0.425, 0.19), "巡迴門診", font=k, fill=30)
    for j in range(5):
        y = 0.31 + j * 0.05
        s.line([(0.41, y), (0.6 - (j % 2) * 0.05, y + 0.002)], 120, 1.5)
    for x, y in (a, b, c, d):
        s.rect(x - 0.012, y - 0.012, x + 0.012, y + 0.012, 200)
    s.rect(0.66, 0.12, 0.96, 0.4, 232, 70, 2)
    s.poly([(0.66, 0.4), (0.66, 0.3), (0.73, 0.2), (0.79, 0.29), (0.86, 0.17), (0.96, 0.31), (0.96, 0.4)], 170)
    s.rect(0.66, 0.12, 0.96, 0.4, None, 70, 2)
    s.line([(0.81, 0.12), (0.81, 0.4)], 70, 2)
    s.rect(0.36, 0.7, 0.62, 0.74, 140, 60, 1)
    for x in (0.38, 0.6):
        s.line([(x, 0.74), (x, 0.86)], 70, 2)
    s.rect(0.68, 0.6, 0.98, 0.64, 150, 60, 1.5)
    for x in (0.7, 0.96):
        s.line([(x, 0.64), (x, 0.9)], 70, 2)
    s.poly([(0.7, 0.6), (0.77, 0.56), (0.84, 0.6)], 245, 60, 1)
    s.line([(0.77, 0.56), (0.77, 0.6)], 100, 1)
    fn = serif(s.h * 0.04, 800)
    for i in range(6):
        x = 0.85 + i * 0.02
        s.rect(x, 0.47, x + 0.018, 0.6, 236 - (i % 2) * 20, 60, 1)
        s.rect(x + 0.002, 0.44, x + 0.016, 0.47, 250, 60, 1)
    s.d.text(s.P(0.852, 0.4), "1 2 3 …", font=fn, fill=40)
    s.person(0.44, 0.88, 0.26, 70)
    s.person(0.53, 0.88, 0.2, 90)


def _clinic_fridge(s, rng):
    """A village clinic's store room, still in use: on the left the stone-time keeping cabinet standing
    dark, its cable unplugged on the floor and a "暫停使用" notice taped across its door; on the right an
    ordinary refrigerator brought back into service, its door open on shelves of bottles and a worker
    lifting a crate of medicines in; on the table the paper delivery slips on a clipboard, numbered in the
    order the deliveries came, and the original receipts kept apart in their own clipped bundle; through
    the window the van that brought them (the clue: the stone freight stopped, so the old way came back).
    People at work - not a ruin."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.78, 1, 1, 178)
    for j in range(4):
        s.line([(0, 0.82 + j * 0.05), (1, 0.82 + j * 0.05)], 160, 1)
    for j in range(9):
        s.line([(0.06 + j * 0.12, 0.78), (j * 0.13, 1.0)], 160, 1)
    # (the window, and the van outside it)
    s.rect(0.34, 0.08, 0.62, 0.42, 238, 60, 2)
    s.rect(0.35, 0.33, 0.61, 0.41, 176)
    s.rect(0.4, 0.2, 0.53, 0.33, 150, 50, 1.5)
    s.poly([(0.53, 0.23), (0.57, 0.23), (0.59, 0.27), (0.59, 0.33), (0.53, 0.33)], 150, 50, 1.5)
    s.poly([(0.54, 0.24), (0.565, 0.24), (0.58, 0.27), (0.54, 0.27)], 222)
    for x in (0.43, 0.555):
        s.disc(x, 0.335, 0.022, 50)
        s.disc(x, 0.335, 0.008, 170)
    s.rect(0.34, 0.08, 0.62, 0.42, None, 60, 2)
    s.rect(0.33, 0.42, 0.63, 0.44, 190, 60, 1)
    # (the stone-time cabinet, dark, unplugged, a notice across it)
    s.d.rounded_rectangle([s.P(0.03, 0.14), s.P(0.22, 0.79)], radius=int(s.h * 0.03), fill=168, outline=50,
                          width=int(s.h / 200))
    s.disc(0.125, 0.3, 0.085, 110, 50, 2)
    s.poly([(0.105, 0.27), (0.13, 0.245), (0.155, 0.265), (0.15, 0.32), (0.12, 0.34), (0.1, 0.31)], 132, 70, 1)
    s.line([(0.11, 0.29), (0.14, 0.3), (0.13, 0.32)], 150, 1)
    for i in range(3):
        s.disc(0.075 + i * 0.03, 0.44, 0.009, 96, 60, 1)
    s.line([(0.05, 0.48), (0.2, 0.48)], 120, 1)
    s.line([(0.05, 0.72), (0.2, 0.72)], 120, 1)
    a, b, c, d = (0.035, 0.53), (0.215, 0.5), (0.225, 0.62), (0.045, 0.65)
    s.poly([a, b, c, d], 248, 70, 1.5)
    for x, y in (a, b, c, d):
        s.poly([(x - 0.012, y - 0.01), (x + 0.012, y - 0.014), (x + 0.013, y + 0.01), (x - 0.011, y + 0.014)], 205)
    f = kai(s.h * 0.055, True)
    s.d.text(s.P(0.06, 0.54), "暫停使用", font=f, fill=30)
    s.line([(0.12, 0.79), (0.1, 0.88), (0.16, 0.94), (0.21, 0.92)], 60, 3)
    s.rect(0.21, 0.905, 0.23, 0.935, 60)
    s.rect(0.25, 0.44, 0.28, 0.49, 236, 70, 1)
    for x in (0.259, 0.271):
        s.line([(x, 0.455), (x, 0.472)], 70, 2)
    # (the ordinary refrigerator, back in service, its door open)
    s.rect(0.7, 0.12, 0.89, 0.8, 226, 50, 2)
    s.rect(0.715, 0.15, 0.875, 0.77, 246, 80, 1)
    for j in range(4):
        y = 0.28 + j * 0.13
        s.line([(0.715, y), (0.875, y)], 120, 2)
        for i in range(4 - j % 2):
            x = 0.73 + i * 0.035
            s.rect(x, y - 0.07, x + 0.02, y, 190 - (i % 2) * 40, 70, 1)
            s.rect(x + 0.005, y - 0.085, x + 0.015, y - 0.07, 150)
    s.poly([(0.89, 0.12), (0.98, 0.16), (0.98, 0.84), (0.89, 0.8)], 206, 50, 2)
    for y in (0.34, 0.54, 0.7):
        s.line([(0.9, y), (0.97, y + 0.03)], 120, 2)
    s.line([(0.96, 0.4), (0.96, 0.5)], 60, 3)
    # (the worker lifting the crate of medicines in)
    s.person(0.64, 0.92, 0.42, 66, arm=(0.7, 0.63))
    s.rect(0.68, 0.6, 0.79, 0.68, 176, 50, 1.5)
    s.rect(0.725, 0.615, 0.745, 0.665, 70)
    s.rect(0.71, 0.63, 0.76, 0.65, 70)
    s.rect(0.82, 0.86, 0.95, 0.96, 160, 50, 1.5)
    s.rect(0.875, 0.88, 0.895, 0.94, 80)
    s.rect(0.86, 0.9, 0.91, 0.92, 80)
    # (the table: the numbered delivery slips, the original receipts clipped apart)
    s.rect(0.3, 0.7, 0.6, 0.74, 140, 50, 1.5)
    for x in (0.32, 0.58):
        s.line([(x, 0.74), (x, 0.9)], 60, 3)
    s.rect(0.37, 0.5, 0.48, 0.7, 246, 60, 1.5)
    s.rect(0.405, 0.485, 0.445, 0.51, 80)
    fn = serif(s.h * 0.034, 800)
    for j in range(3):
        y = 0.53 + j * 0.05
        s.d.text(s.P(0.38, y), str(j + 1), font=fn, fill=40)
        s.line([(0.4, y + 0.025), (0.47 - (j % 2) * 0.02, y + 0.025)], 120, 1.5)
    for i in range(3):
        x0, y0 = 0.5 + i * 0.012, 0.61 - i * 0.012
        s.rect(x0, y0, x0 + 0.07, y0 + 0.08, 236 - i * 8, 70, 1)
    s.rect(0.535, 0.575, 0.56, 0.6, 60)
    s.person(0.3, 0.93, 0.36, 90, arm=(0.37, 0.62))


def ty_clinic(s, era, rng, note=""):
    if "冷藏" in note:
        # (the idle stone cabinet and the old refrigerator taking the crates - the picture is the clue)
        _clinic_fridge(s, rng)
        return
    if "時刻表" in note or "病歷" in note:
        # (the timetable under the round-clinic notice, the folders kept in order - the picture is the clue)
        _clinic_notices(s, rng)
        return
    s.gradient(0, 0.78, 220, 204)
    s.rect(0, 0.78, 1, 1, 170)
    if era in ("modern", "future", "industrial"):
        for j in range(3):
            x = 0.1 + j * 0.3
            s.rect(x, 0.66, x + 0.22, 0.72, 235, 60, 1)
            s.line([(x, 0.72), (x, 0.82)], 60, 2)
            s.line([(x + 0.22, 0.72), (x + 0.22, 0.82)], 60, 2)
        s.rect(0.46, 0.12, 0.54, 0.3, 235, 60, 1)
        s.rect(0.48, 0.17, 0.52, 0.25, 120)
        s.rect(0.465, 0.19, 0.535, 0.23, 120)
    else:
        for r in range(3):
            y = 0.18 + r * 0.14
            s.line([(0.05, y + 0.1), (0.95, y + 0.1)], 90, 3)
            for i in range(12):
                x = 0.07 + i * 0.075
                s.oval(x, y + 0.06, 0.02, 0.035, 200 - (i % 3) * 30, 60, 1)
        s.rect(0.1, 0.66, 0.9, 0.74, 130, 50, 2)
    s.person(0.7, 0.92, 0.3, 60)


def _rubbing_table(s, rng):
    """A collection room of the 1880s - cabinets of small drawers, an arched window, a glass case of
    specimens - and on the long table three rubbings taken from fish carvings in three places: nearly the
    same fish on each, but one counted in strokes, one in dots and one in wedges, each with its own
    offering book beside it and its own tag (甲, 乙, 丙), a scholar tying on the third tag rather than
    drawing one chart for all (the clue: the marks look alike but count differently, so they are kept
    apart)."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 208)
    s.rect(0, 0.84, 1, 1, 170)
    s.rect(0.02, 0.06, 0.25, 0.6, 140, 50, 2)
    for r in range(8):
        for c in range(3):
            x, y = 0.035 + c * 0.071, 0.085 + r * 0.063
            s.rect(x, y, x + 0.06, y + 0.05, 172, 70, 1)
            s.disc(x + 0.03, y + 0.025, 0.006, 70)
    rx = 0.1 / k
    s.oval(0.5, 0.18, rx, 0.1, 238, 60, 2)
    s.rect(0.4, 0.18, 0.6, 0.5, 238)
    s.line([(0.4, 0.18), (0.4, 0.5), (0.6, 0.5), (0.6, 0.18)], 60, 2)
    s.line([(0.5, 0.08), (0.5, 0.5)], 90, 2)
    s.line([(0.4, 0.3), (0.6, 0.3)], 90, 2)
    s.rect(0.7, 0.08, 0.98, 0.56, 196, 50, 2)
    for y in (0.22, 0.38):
        s.line([(0.7, y), (0.98, y)], 90, 2)
    s.poly([(0.73, 0.22), (0.75, 0.17), (0.79, 0.16), (0.81, 0.22)], 120, 60, 1)
    for i in range(3):
        x = 0.84 + i * 0.045
        s.rect(x, 0.15, x + 0.03, 0.22, 226, 70, 1)
        s.rect(x + 0.005, 0.13, x + 0.025, 0.15, 120)
    s.oval(0.77, 0.34, 0.035, 0.03, 150, 60, 1)
    s.poly([(0.86, 0.38), (0.88, 0.3), (0.92, 0.29), (0.95, 0.38)], 135, 60, 1)
    for x in (0.78, 0.9):
        s.rect(x, 0.43, x + 0.05, 0.47, 236, 80, 1)
    # (the scholar behind the table, then the table over him)
    s.person(0.57, 0.86, 0.52, 62)
    s.poly([(0.06, 0.53), (0.94, 0.53), (0.99, 0.84), (0.01, 0.84)], 150, 50, 2)
    s.rect(0.01, 0.84, 0.99, 0.87, 120, 50, 1.5)
    for x in (0.04, 0.96):
        s.line([(x, 0.87), (x, 0.99)], 60, 4)
    f = kai(s.h * 0.04, True)
    for i, mark in enumerate(("stroke", "dot", "wedge")):
        x0 = 0.07 + i * 0.3
        # (a rubbing: the sheet inked dark, what was cut in the stone left white - drawn solid and broad so
        # it still reads once the 1880s page engraves it into hatching)
        s.rect(x0, 0.57, x0 + 0.17, 0.81, 52, 30, 1)
        _carved_fish(s, x0 + 0.075, 0.635, 0.075, 0.028, 222, line=222)
        s.disc(x0 + 0.075 - 0.045 * k, 0.63, 0.008, 52)
        if mark == "stroke":
            for j in range(5):
                x = x0 + 0.025 + j * 0.026
                s.rect(x, 0.69, x + 0.011, 0.785, 222)
        elif mark == "dot":
            for j in range(4):
                s.disc(x0 + 0.05 + (j % 2) * 0.05, 0.71 + (j // 2) * 0.05, 0.018, 222)
        else:
            for j in range(2):
                x = x0 + 0.05 + j * 0.06
                s.poly([(x - 0.022, 0.69), (x + 0.022, 0.69), (x, 0.785)], 222)
        s.rect(x0 + 0.185, 0.62, x0 + 0.275, 0.8, 228, 60, 1)
        s.line([(x0 + 0.23, 0.62), (x0 + 0.23, 0.8)], 90, 1.5)
        for j in range(4):
            y = 0.66 + j * 0.035
            s.line([(x0 + 0.195, y), (x0 + 0.222, y)], 140, 1)
            s.line([(x0 + 0.238, y), (x0 + 0.265, y)], 140, 1)
        name = "甲乙丙"[i]
        if i < 2:
            tx, ty = x0 + 0.115, 0.535
            s.line([(x0 + 0.16, 0.575), (tx + 0.03, ty + 0.04)], 60, 1)
        else:
            tx, ty = 0.66, 0.44
            s.line([(0.57, 0.86 - 0.52 * 0.7), (tx + 0.01, ty + 0.03)], 62, 3)
            s.line([(tx + 0.045, ty + 0.05), (x0 + 0.15, 0.575)], 60, 1)
        s.rect(tx, ty, tx + 0.055, ty + 0.05, 246, 60, 1.5)
        s.disc(tx + 0.01, ty + 0.012, 0.005, 60)
        s.d.text(s.P(tx + 0.017, ty + 0.004), name, font=f, fill=30)


def _school_wait(s, rng):
    """A village classroom after school, still in use: next lesson's reminder chalked on the board, a few
    children reading and writing at their desks while they wait, the school bags left on the empty desks,
    a plate of snacks the volunteers brought, and at the open door the teacher with the pickup list -
    who has come, and which neighbour may take whom; through the window an ordinary car waiting (the clue:
    the transfers stopped, so the children wait to be fetched, and their things are kept for the next
    lesson). People still at it - not a ruin."""
    s.rect(0, 0, 1, 1, 216)
    s.rect(0, 0.74, 1, 1, 178)
    for j in range(5):
        s.line([(0, 0.78 + j * 0.045), (1, 0.78 + j * 0.045)], 164, 1)
    s.rect(0.2, 0.08, 0.6, 0.36, 66, 40, 3)
    s.rect(0.2, 0.36, 0.6, 0.38, 150, 40, 1)
    s.d.text(s.P(0.24, 0.12), "明天帶作業簿", font=kai(s.h * 0.052, True), fill=226)
    for j in range(3):
        y = 0.23 + j * 0.04
        s.line([(0.24, y), (0.5 - j * 0.05, y)], 190, 2)
    for x, w in ((0.27, 0.02), (0.31, 0.015)):
        s.rect(x, 0.365, x + w, 0.375, 240)
    # (the window: an ordinary car waiting outside)
    s.rect(0.64, 0.1, 0.84, 0.4, 236, 40, 2)
    s.rect(0.645, 0.32, 0.835, 0.395, 176)
    s.poly([(0.67, 0.33), (0.68, 0.29), (0.72, 0.27), (0.78, 0.27), (0.8, 0.3), (0.81, 0.33)], 120, 40, 1.5)
    s.poly([(0.69, 0.3), (0.72, 0.28), (0.745, 0.28), (0.745, 0.3)], 220)
    for x in (0.695, 0.785):
        s.disc(x, 0.335, 0.016, 40)
    s.oval(0.66, 0.2, 0.03, 0.06, 150)
    s.rect(0.64, 0.1, 0.84, 0.4, None, 40, 2)
    s.line([(0.74, 0.1), (0.74, 0.4)], 40, 2)
    s.rect(0.63, 0.4, 0.85, 0.42, 190, 40, 1)
    # (the open door and the teacher with the pickup list)
    s.rect(0.88, 0.16, 0.99, 0.76, 150, 40, 2)
    s.rect(0.895, 0.18, 0.99, 0.76, 92)
    s.person(0.84, 0.92, 0.44, 60, arm=(0.8, 0.56))
    s.rect(0.745, 0.5, 0.81, 0.6, 246, 40, 1.5)
    s.rect(0.765, 0.49, 0.79, 0.51, 60)
    for j in range(4):
        y = 0.525 + j * 0.018
        s.line([(0.752, y), (0.8 - (j % 2) * 0.015, y)], 110, 1.5)
        if j < 2:
            s.line([(0.752, y - 0.004), (0.756, y + 0.002), (0.762, y - 0.008)], 40, 1.5)
    # (the desks: children at three, bags left on the others)
    k = s.h / s.w
    seats = ((0.24, 0.66, "child"), (0.44, 0.66, "bag"), (0.64, 0.66, "child"),
             (0.16, 0.88, "bag"), (0.38, 0.88, "child"), (0.6, 0.88, "bag"))
    for x, y, who in seats:
        if who == "child":
            s.person(x, y + 0.04, 0.24, 70)
        s.poly([(x - 0.08, y - 0.06), (x + 0.08, y - 0.06), (x + 0.09, y - 0.03), (x - 0.09, y - 0.03)], 170, 40, 1.5)
        for dx in (-0.075, 0.075):
            s.line([(x + dx, y - 0.03), (x + dx, y + 0.06)], 50, 2.5)
        if who == "child":
            s.poly([(x - 0.04, y - 0.055), (x + 0.02, y - 0.06), (x + 0.025, y - 0.04), (x - 0.035, y - 0.035)], 244, 40, 1)
            s.line([(x - 0.01, y - 0.058), (x - 0.006, y - 0.037)], 120, 1)
        else:
            s.d.rounded_rectangle([s.P(x - 0.03, y - 0.13), s.P(x + 0.03, y - 0.055)], radius=int(s.h * 0.012),
                                  fill=120, outline=40, width=int(s.h / 200))
            s.line([(x - 0.03, y - 0.1), (x + 0.03, y - 0.1)], 40, 1.5)
            s.line([(x - 0.012, y - 0.13), (x - 0.008, y - 0.15), (x + 0.008, y - 0.15), (x + 0.012, y - 0.13)], 40, 1.5)
    s.rect(0.01, 0.5, 0.14, 0.53, 160, 40, 1.5)
    for x in (0.02, 0.13):
        s.line([(x, 0.53), (x, 0.74)], 50, 2.5)
    s.oval(0.06, 0.49, 0.06 / k * k * 0.9, 0.012, 240, 40, 1)
    for j in range(4):
        s.disc(0.04 + j * 0.013, 0.482, 0.008, 150)
    for x in (0.105, 0.125):
        s.rect(x, 0.465, x + 0.012, 0.5, 236, 40, 1)


def _two_trays(s, rng):
    """A collection room of the 1680s - a tall cabinet of specimens behind: jars, shells, stones, a mounted
    fish - and on the table in front two trays of finds that look alike, fish bones and potsherds in each,
    each tray with its own hand-written label hung from its rim: 河岸舊壇 (the old riverside altar) and
    民居遺址 (a house site); a notebook, ink and quill between them (the clue: the same remains turn up
    where people only ate, so bones beside an altar do not prove an offering - the finds are kept apart
    by where they came from). Drawn in strong lights and darks so it survives the engraved page."""
    k = s.h / s.w
    # (laid out for the newspaper's wide picture frame, about 2.5 wide to 1 high)
    s.rect(0, 0, 1, 1, 212)
    s.rect(0, 0.9, 1, 1, 168)
    # (the specimen cabinet: dark inside, so what stands on its shelves shows light)
    s.rect(0.03, 0.03, 0.97, 0.43, 118, 40, 2.5)
    s.rect(0.045, 0.045, 0.955, 0.41, 84)
    for y in (0.15, 0.28, 0.41):
        s.rect(0.04, y - 0.012, 0.96, y + 0.006, 150, 40, 1.5)
    for x in (0.34, 0.66):
        s.line([(x, 0.045), (x, 0.41)], 120, 3)
    for i, x in enumerate((0.08, 0.13, 0.18, 0.23, 0.28)):
        h = 0.055 + (i % 2) * 0.025
        s.rect(x, 0.138 - h, x + 0.03, 0.138, 226, 40, 1.5)
        s.rect(x - 0.003, 0.138 - h - 0.012, x + 0.033, 0.138 - h, 150, 40, 1)
    for x in (0.4, 0.47, 0.54, 0.61):
        arc = [(x + 0.022 * math.cos(t), 0.138 - 0.06 * math.sin(t)) for t in np.linspace(0.2, math.pi - 0.2, 7)]
        s.poly([(x, 0.138)] + arc, 214, 40, 1.5)
        for ax, ay in arc[1:-1]:
            s.line([(x, 0.138), (ax, ay)], 90, 1)
    s.rect(0.7, 0.06, 0.93, 0.13, 196, 40, 1.5)
    _fish(s, 0.81, 0.095, 0.03, 236)
    for i, x in enumerate((0.08, 0.15, 0.22, 0.29, 0.4, 0.48, 0.56)):
        s.oval(x, 0.245, 0.022 + (i % 2) * 0.008, 0.022, 200 - (i % 3) * 20, 40, 1.5)
    for x in (0.72, 0.79, 0.86, 0.93):
        s.rect(x - 0.02, 0.17, x + 0.02, 0.268, 230, 40, 1.5)
        s.line([(x - 0.012, 0.21), (x + 0.012, 0.21)], 120, 1)
    for i in range(12):
        x = 0.06 + i * 0.075
        s.rect(x, 0.33, x + 0.045, 0.405, 160 + (i % 3) * 30, 40, 1)
    # (the table, its top seen from a little above)
    s.poly([(0.05, 0.46), (0.95, 0.46), (0.99, 0.71), (0.01, 0.71)], 150, 40, 2)
    s.rect(0.01, 0.71, 0.99, 0.75, 110, 40, 1.5)
    for x in (0.04, 0.96):
        s.line([(x, 0.75), (x, 0.97)], 40, 5)
    # (the two trays, alike: bones and sherds in each - dark on a pale lining and bold, since the 1680s
    # page engraves it and light bones on a dark ground vanish into the hatching)
    for i, (x0, x1) in enumerate(((0.09, 0.41), (0.59, 0.91))):
        s.poly([(x0 + 0.015, 0.48), (x1 - 0.015, 0.48), (x1, 0.69), (x0, 0.69)], 80, 30, 2.5)
        s.poly([(x0 + 0.027, 0.497), (x1 - 0.027, 0.497), (x1 - 0.013, 0.673), (x0 + 0.013, 0.673)], 238)
        cx = (x0 + x1) / 2
        _fishbone(s, cx - 0.065 + i * 0.015, 0.578, 0.075, 30, bold=1.7)
        _fishbone(s, cx + 0.06 - i * 0.02, 0.6, 0.062, 30, bold=1.7)
        for sx, sy in ((cx + 0.115 - i * 0.01, 0.535), (cx - 0.13 + i * 0.01, 0.635)):
            s.poly([(sx, sy - 0.025), (sx + 0.025, sy - 0.015), (sx + 0.022, sy + 0.02), (sx - 0.004, sy + 0.015)], 110, 30, 2)
        # (its label, hung from the rim on a string over the table's edge)
        name = ("河岸舊壇", "民居遺址")[i]
        s.line([(cx - 0.05, 0.69), (cx - 0.04, 0.76)], 30, 2)
        s.line([(cx + 0.05, 0.69), (cx + 0.04, 0.76)], 30, 2)
        s.rect(cx - 0.12, 0.76, cx + 0.12, 0.94, 250, 30, 2.5)
        s.d.text(s.P(cx - 0.1, 0.785), name, font=kai(s.h * 0.12, True), fill=15)
    # (the notebook, ink and quill between them)
    s.poly([(0.465, 0.6), (0.5, 0.59), (0.535, 0.6), (0.537, 0.64), (0.5, 0.632), (0.463, 0.64)], 240, 40, 1.5)
    s.line([(0.5, 0.59), (0.5, 0.632)], 90, 1)
    s.oval(0.5, 0.555, 0.02, 0.022, 40)
    s.line([(0.504, 0.55), (0.522, 0.47)], 40, 2)


def _village_library(s, rng):
    """A mountain village library in the autumn of 2071, still open: residents choosing books at the
    wooden shelves, children reading picture books at the table under a window onto the hills, and at the
    counter the open lending book, a tied stack of books waiting for the delivery that has stopped, and a
    hand-written notice for next week's story time (the clue: the cross-district deliveries are held up,
    so loans wait and the library goes on with what it has, still planning next week). People still at it -
    not a ruin."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.8, 1, 1, 172)
    for j in range(5):
        s.line([(0, 0.82 + j * 0.04), (1, 0.82 + j * 0.04)], 156, 1)
    # (the shelves, full, their books of every shade)
    s.rect(0.02, 0.04, 0.35, 0.8, 104, 40, 2.5)
    for r in range(5):
        y1 = 0.18 + r * 0.14
        s.rect(0.035, y1 - 0.125, 0.335, y1, 196)
        x = 0.04
        while x < 0.32:
            bw = 0.011 + rng.random() * 0.011
            bh = 0.075 + rng.random() * 0.04
            if r == 1 and 0.18 < x < 0.22:
                x += 0.03
                continue
            s.rect(x, y1 - bh, min(x + bw, 0.33), y1, int(70 + rng.random() * 150), 40, 1)
            x += bw + 0.003
        s.rect(0.03, y1, 0.34, y1 + 0.015, 128, 40, 1)
    # (two residents choosing: one reaching for a book, one reading where she stands)
    s.person(0.15, 0.9, 0.52, 46, arm=(0.2, 0.3))
    s.rect(0.195, 0.24, 0.22, 0.31, 236, 40, 1.5)
    s.person(0.29, 0.9, 0.46, 60, arm=(0.33, 0.55))
    s.poly([(0.305, 0.53), (0.33, 0.51), (0.355, 0.53), (0.355, 0.57), (0.33, 0.555), (0.305, 0.57)], 244, 40, 1)
    # (the window onto the hills, over the reading table)
    s.rect(0.42, 0.06, 0.64, 0.36, 238, 40, 2.5)
    s.poly([(0.425, 0.3), (0.47, 0.17), (0.51, 0.24), (0.565, 0.13), (0.635, 0.27), (0.635, 0.355), (0.425, 0.355)], 150)
    for j in range(7):
        x = 0.435 + j * 0.03
        s.poly([(x, 0.355), (x + 0.012, 0.3 - (j % 2) * 0.02), (x + 0.024, 0.355)], 96)
    s.line([(0.53, 0.06), (0.53, 0.36)], 40, 2.5)
    s.line([(0.42, 0.21), (0.64, 0.21)], 40, 2.5)
    s.rect(0.41, 0.36, 0.65, 0.38, 176, 40, 1.5)
    # (the children behind the reading table, picture books open in front of them)
    for x, h, tone in ((0.43, 0.27, 66), (0.53, 0.24, 84), (0.63, 0.28, 56)):
        s.person(x, 0.72, h, tone)
    s.poly([(0.37, 0.6), (0.69, 0.6), (0.71, 0.645), (0.35, 0.645)], 150, 40, 2)
    for x in (0.38, 0.68):
        s.line([(x, 0.645), (x, 0.86)], 50, 3)
    for x in (0.43, 0.53, 0.63):
        s.poly([(x - 0.04, 0.605), (x, 0.598), (x + 0.04, 0.605), (x + 0.042, 0.635), (x, 0.628), (x - 0.042, 0.635)],
               246, 40, 1)
        s.line([(x, 0.598), (x, 0.628)], 110, 1)
        s.disc(x - 0.02, 0.615, 0.008, 120)
    # (the counter: the librarian writing in the lending book, the stack waiting to go)
    s.rect(0.73, 0.06, 0.97, 0.15, 244, 40, 2)
    s.d.text(s.P(0.755, 0.075), "借還書處", font=kai(s.h * 0.05, True), fill=40)
    s.person(0.82, 0.68, 0.44, 62, arm=(0.77, 0.45))
    s.rect(0.69, 0.47, 1.0, 0.51, 176, 40, 2)
    s.rect(0.7, 0.51, 0.99, 0.86, 120, 40, 2)
    s.poly([(0.71, 0.47), (0.715, 0.44), (0.75, 0.435), (0.785, 0.44), (0.79, 0.47)], 246, 40, 1.5)
    s.line([(0.75, 0.435), (0.75, 0.47)], 110, 1)
    for j in range(3):
        y = 0.446 + j * 0.008
        s.line([(0.72, y), (0.744, y)], 120, 1)
        s.line([(0.758, y), (0.782, y)], 120, 1)
    for j, (bw, tone) in enumerate(((0.07, 90), (0.064, 200), (0.072, 140), (0.06, 70), (0.066, 220))):
        y = 0.465 - j * 0.022
        s.rect(0.9 - bw / 2, y - 0.02, 0.9 + bw / 2, y, tone, 40, 1)
    s.line([(0.9, 0.36), (0.9, 0.465)], 30, 2)
    s.line([(0.865, 0.42), (0.935, 0.42)], 30, 2)
    s.rect(0.94, 0.37, 0.99, 0.41, 246, 40, 1)
    s.d.text(s.P(0.943, 0.372), "待送", font=kai(s.h * 0.03, True), fill=30)
    # (the hand-written notice taped on the counter's front)
    s.rect(0.735, 0.55, 0.955, 0.8, 246, 40, 2)
    for x, y in ((0.735, 0.55), (0.935, 0.55)):
        s.rect(x - 0.01, y - 0.012, x + 0.03, y + 0.012, 200)
    f = kai(s.h * 0.06, True)
    s.d.text(s.P(0.765, 0.575), "下週", font=f, fill=30)
    s.d.text(s.P(0.75, 0.66), "故事時間", font=f, fill=30)
    s.line([(0.75, 0.765), (0.94, 0.765)], 90, 1.5)
    s.disc(0.915, 0.6, 0.02, None, 60, 1.5)


def _xmas_card(s, x0, y0, x1, y1):
    """One printed holiday card of the 1840s, folded in three: a family at a laden table in the middle
    panel, a small figure giving to the poor in each side panel - drawn as dark lines on a pale card so
    the engraved page keeps it."""
    s.rect(x0, y0, x1, y1, 248, 30, 2)
    w = x1 - x0
    a, b = x0 + w * 0.27, x0 + w * 0.73
    s.line([(a, y0), (a, y1)], 60, 1.5)
    s.line([(b, y0), (b, y1)], 60, 1.5)
    hh = y1 - y0
    # (the middle panel: heads round a table, a raised glass)
    ty = y0 + hh * 0.62
    s.rect(a + w * 0.04, ty, b - w * 0.04, ty + hh * 0.08, 60)
    for j in range(4):
        hx = a + w * (0.08 + j * 0.1)
        s.disc(hx, ty - hh * 0.14, hh * 0.07, 50)
        s.rect(hx - w * 0.025, ty - hh * 0.07, hx + w * 0.025, ty, 90)
    s.line([(b - w * 0.08, ty - hh * 0.2), (b - w * 0.06, ty - hh * 0.36)], 40, 1.5)
    s.line([(a + w * 0.06, y0 + hh * 0.86), (b - w * 0.06, y0 + hh * 0.86)], 90, 1.5)
    # (the side panels: one small standing figure each)
    for cx in (x0 + w * 0.135, x0 + w * 0.865):
        s.disc(cx, y0 + hh * 0.34, hh * 0.06, 60)
        s.poly([(cx - w * 0.04, y0 + hh * 0.42), (cx + w * 0.04, y0 + hh * 0.42), (cx + w * 0.05, y0 + hh * 0.82),
                (cx - w * 0.05, y0 + hh * 0.82)], 120, 40, 1)


def _envelope(s, x0, y0, x1, y1, written=False, stamp=False):
    s.rect(x0, y0, x1, y1, 246, 30, 2)
    mx = (x0 + x1) / 2
    s.line([(x0, y0), (mx, y0 + (y1 - y0) * 0.45), (x1, y0)], 60, 1.5)
    if written:
        # (a hand-written address: three lines of looping script)
        for j in range(3):
            y = y0 + (y1 - y0) * (0.58 + j * 0.13)
            xa = x0 + (x1 - x0) * (0.2 + j * 0.05)
            pts = [(xa + t * (x1 - x0) * 0.55 / 12, y + 0.008 * math.sin(t * 1.7)) for t in range(13)]
            s.line(pts, 30, 1.5)
    if stamp:
        # (the penny stamp of 1840 in the corner)
        s.rect(x1 - (x1 - x0) * 0.2, y0 + (y1 - y0) * 0.08, x1 - (x1 - x0) * 0.05, y0 + (y1 - y0) * 0.38, 40)


def _card_shop(s, rng):
    """A London stationer's in December 1843, when printed holiday cards were first sold: a rack of the new
    cards on the wall under a sign, shelves of paper and ink behind the counter, and on the counter cards
    showing a family at a laden table, envelopes and one already addressed by hand with its penny stamp,
    an inkwell and quill; the shopkeeper behind, and before the window two customers choosing cards to
    send to family far away (the clue: ordinary people writing ahead, sure of a reply and of seeing one
    another next year). Drawn as dark lines on pale things so the engraved page keeps it, laid out for the
    newspaper's wide, low frame."""
    s.rect(0, 0, 1, 1, 212)
    s.rect(0, 0.88, 1, 1, 168)
    for j in range(3):
        s.line([(0, 0.91 + j * 0.03), (1, 0.91 + j * 0.03)], 140, 1)
    # (the rack of new cards on the wall, under its sign)
    s.rect(0.03, 0.04, 0.3, 0.46, 250, 30, 2.5)
    s.d.text(s.P(0.062, 0.06), "節日賀卡", font=kai(s.h * 0.1, True), fill=20)
    s.line([(0.035, 0.19), (0.295, 0.19)], 40, 2)
    for r in range(2):
        for c in range(2):
            x = 0.045 + c * 0.13
            y = 0.21 + r * 0.125
            _xmas_card(s, x, y, x + 0.115, y + 0.105)
    # (shelves of paper and ink behind the counter)
    s.rect(0.33, 0.04, 0.69, 0.44, 150, 30, 2)
    for y in (0.17, 0.3, 0.43):
        s.rect(0.33, y, 0.69, y + 0.014, 100, 30, 1)
    for i in range(9):
        x = 0.345 + i * 0.038
        s.rect(x, 0.1 + (i % 3) * 0.015, x + 0.03, 0.17, 240 - (i % 3) * 18, 40, 1.2)
    for i in range(7):
        x = 0.35 + i * 0.048
        s.rect(x, 0.235, x + 0.022, 0.3, 70, 30, 1)
        s.rect(x + 0.005, 0.22, x + 0.017, 0.235, 120, 30, 1)
    for i in range(5):
        x = 0.35 + i * 0.066
        for j in range(4):
            s.rect(x, 0.43 - 0.022 - j * 0.022, x + 0.05, 0.43 - j * 0.022, 244 - j * 10, 40, 1)
    # (the window, bright behind the customers)
    s.rect(0.73, 0.04, 0.97, 0.6, 250, 30, 3)
    s.line([(0.85, 0.04), (0.85, 0.6)], 30, 3)
    for y in (0.22, 0.41):
        s.line([(0.73, y), (0.97, y)], 30, 3)
    s.rect(0.72, 0.6, 0.98, 0.64, 150, 30, 2)
    # (the shopkeeper behind the counter)
    s.person(0.53, 0.86, 0.46, 70, arm=(0.47, 0.6))
    # (the counter, its top seen from a little above)
    s.poly([(0.05, 0.5), (0.68, 0.5), (0.7, 0.74), (0.03, 0.74)], 176, 30, 2)
    s.rect(0.03, 0.74, 0.7, 0.88, 120, 30, 2)
    for x in (0.2, 0.37, 0.54):
        s.line([(x, 0.74), (x, 0.88)], 60, 1.5)
    # (on it: three cards laid out, a stack of envelopes, one addressed and stamped, an inkwell and quill)
    for i, x in enumerate((0.07, 0.21, 0.35)):
        _xmas_card(s, x, 0.53 + (i % 2) * 0.02, x + 0.125, 0.66 + (i % 2) * 0.02)
    for j in range(4):
        _envelope(s, 0.5 - j * 0.003, 0.6 - j * 0.012, 0.58 - j * 0.003, 0.68 - j * 0.012)
    _envelope(s, 0.585, 0.585, 0.675, 0.715, written=True, stamp=True)
    s.oval(0.62, 0.545, 0.018, 0.022, 40)
    s.line([(0.625, 0.54), (0.655, 0.44)], 40, 2)
    s.poly([(0.648, 0.47), (0.665, 0.43), (0.66, 0.475)], 120, 40, 1)
    # (the customers before the window: one holding a card up to look, one reaching for another)
    s.person(0.8, 0.95, 0.6, 50, hat="top", arm=(0.755, 0.47))
    _xmas_card(s, 0.71, 0.4, 0.8, 0.49)
    s.person(0.91, 0.95, 0.54, 76, arm=(0.69, 0.66))


def _picture_notice(s, rng):
    """A mountain village library's entrance in the autumn of 2071: the new paper notice on the wall, each
    line of words with a small picture beside it - a book for borrowing, the return box, a cup for water, a
    chair for waiting - and the old words-only notice kept beside it for comparison; a child pointing up at
    the pictures, an elder reading, the counter and the shelves behind (the clue: notices that can be read
    without reading the words - the kind of thing that would one day let others learn the writing). People
    still at it - not a ruin. Laid out for the newspaper's wide, low frame, the words drawn large so the
    halftone keeps them."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    s.rect(0, 0.84, 1, 1, 176)
    for j in range(4):
        s.line([(0, 0.87 + j * 0.035), (1, 0.87 + j * 0.035)], 160, 1)
    # (the shelves and the counter behind, the librarian at it)
    s.rect(0.66, 0.06, 0.97, 0.5, 150, 30, 2)
    for y in (0.17, 0.28, 0.39, 0.5):
        s.rect(0.66, y - 0.012, 0.97, y, 110, 30, 1)
    for r in range(4):
        for i in range(11):
            x = 0.675 + i * 0.026
            s.rect(x, 0.06 + r * 0.11 + 0.02 + (i % 3) * 0.008, x + 0.02, 0.06 + r * 0.11 + 0.098, 200 - (i % 4) * 25, 40, 1)
    s.person(0.82, 0.8, 0.42, 70)
    s.rect(0.68, 0.6, 0.97, 0.84, 130, 30, 2)
    # (the new notice: each line of words with its picture)
    s.rect(0.04, 0.05, 0.45, 0.82, 250, 30, 3)
    s.d.text(s.P(0.12, 0.07), "館內告示", font=kai(s.h * 0.09, True), fill=15)
    s.line([(0.05, 0.19), (0.44, 0.19)], 40, 2)
    rows = ("借書", "還書", "飲水", "等候")
    for i, word in enumerate(rows):
        y = 0.22 + i * 0.15
        s.rect(0.06, y, 0.12, y + 0.12, 236, 30, 1.5)
        cx, cy = 0.09, y + 0.06
        if i == 0:
            s.poly([(cx - 0.022, cy - 0.035), (cx, cy - 0.025), (cx, cy + 0.04), (cx - 0.022, cy + 0.03)], 90, 20, 1.5)
            s.poly([(cx + 0.022, cy - 0.035), (cx, cy - 0.025), (cx, cy + 0.04), (cx + 0.022, cy + 0.03)], 120, 20, 1.5)
        elif i == 1:
            s.rect(cx - 0.022, cy - 0.03, cx + 0.022, cy + 0.045, 110, 20, 1.5)
            s.rect(cx - 0.014, cy - 0.015, cx + 0.014, cy - 0.005, 245)
        elif i == 2:
            s.poly([(cx - 0.016, cy - 0.035), (cx + 0.016, cy - 0.035), (cx + 0.012, cy + 0.04), (cx - 0.012, cy + 0.04)], 150, 20, 1.5)
            s.rect(cx - 0.014, cy - 0.01, cx + 0.014, cy + 0.035, 90)
        else:
            s.rect(cx - 0.018, cy - 0.04, cx - 0.012, cy + 0.04, 60)
            s.rect(cx - 0.018, cy, cx + 0.02, cy + 0.008, 60)
            s.line([(cx + 0.018, cy + 0.008), (cx + 0.018, cy + 0.04)], 60, 3)
        s.d.text(s.P(0.15, y + 0.012), word, font=kai(s.h * 0.085, True), fill=15)
        s.line([(0.32, y + 0.06), (0.4, y + 0.06)], 30, 3)
        s.poly([(0.4, y + 0.04), (0.425, y + 0.06), (0.4, y + 0.08)], 30)
    # (the old notice, words only, kept beside it)
    s.rect(0.48, 0.1, 0.6, 0.5, 236, 30, 2)
    for j in range(9):
        y = 0.15 + j * 0.038
        s.line([(0.495, y), (0.585 - (j % 3) * 0.01, y)], 110, 2)
    # (a child pointing up at the pictures, an elder reading)
    s.person(0.4, 0.97, 0.3, 64, arm=(0.36, 0.52))
    s.person(0.55, 0.97, 0.46, 84)
    s.line([(0.575, 0.97 - 0.46 * 0.6), (0.585, 0.97)], 60, 2.5)


def ty_scholar(s, era, rng, note=""):
    if "小圖" in note:
        # (the library's notice with a picture beside every line - the picture is the clue)
        _picture_notice(s, rng)
        return
    if "賀卡" in note:
        # (the first holiday cards on a stationer's counter - the picture is the clue)
        _card_shop(s, rng)
        return
    if "魚骨" in note:
        # (two trays of alike finds from an altar and a house, kept apart by their labels - the picture
        # is the clue)
        _two_trays(s, rng)
        return
    if "圖書館" in note or "借閱" in note:
        # (the library still lending, its delivered books held up - the picture is the clue)
        _village_library(s, rng)
        return
    if "接送" in note or "學童" in note:
        # (the classroom where the children wait to be fetched - the picture is the clue)
        _school_wait(s, rng)
        return
    if "摹本" in note:
        # (three rubbings, one fish, three ways of counting, three tags - the picture is the clue)
        _rubbing_table(s, rng)
        return
    s.gradient(0, 1, 214, 196)
    for r in range(3):
        y = 0.15 + r * 0.16
        s.line([(0.55, y + 0.13), (0.95, y + 0.13)], 90, 3)
        for i in range(10):
            x = 0.56 + i * 0.038
            s.rect(x, y + 0.02 + (i % 3) * 0.01, x + 0.03, y + 0.13, 140 + (i % 4) * 25, 60, 1)
    s.poly([(0.08, 0.66), (0.5, 0.66), (0.54, 0.74), (0.04, 0.74)], 140, 50, 2)
    for x in (0.08, 0.5):
        s.line([(x, 0.74), (x, 0.95)], 60, 3)
    s.rect(0.14, 0.6, 0.26, 0.66, 235, 60, 1)
    s.rect(0.3, 0.56, 0.36, 0.66, 160, 60, 1)
    s.glow(0.42, 0.52, 0.12, 240)
    s.rect(0.415, 0.55, 0.425, 0.66, 230)
    s.person(0.22, 0.9, 0.42, 60, arm=(0.2, 0.64))


def _stone_photos(s, rng):
    """Three photographs of one stone side by side on a table: the same outline and the same chipped
    corner in each, the lines inside it somewhere else in every one - a picture that is itself the clue
    (user request: only a few pages have one, so each should count)."""
    s.gradient(0, 1, 175, 150)
    k = s.h / s.w
    outline = [(-0.5, 0.5), (-0.56, -0.08), (-0.26, -0.5), (0.18, -0.47), (0.4, -0.3), (0.28, -0.16),
               (0.52, -0.06), (0.46, 0.5)]
    for i in range(3):
        cx, w, y0, h = 0.19 + i * 0.31, 0.27, 0.16, 0.66
        s.rect(cx - w / 2, y0 - 0.05, cx + w / 2, y0 + h + 0.1, 240, 90, 1)
        s.rect(cx - w / 2 + 0.018, y0, cx + w / 2 - 0.018, y0 + h, 62)
        r, cy = 0.22, y0 + h * 0.52
        s.poly([(cx + px * r * k * 1.5, cy + py * r) for px, py in outline], 168, 225, 2)
        for j in range(3):
            phase = i * 2.3 + j * 1.7
            pts = [(cx + ((j - 1) * 0.24 + math.sin(t * 5 + phase) * 0.1) * r * k * 1.5, cy + (0.38 - t * 0.72) * r)
                   for t in np.linspace(0, 1, 12)]
            s.line(pts, 248, 2)


def _ledger_chart(s, rng):
    """Two stations' books side by side: the same amount sent out and taken in, the clocks round the one
    that sent it drifting away and round the one that took it steady - the picture is the clue."""
    s.gradient(0, 1, 236, 226)
    f = serif(s.h * 0.075, 800)
    for i, drift in ((0, True), (1, False)):
        x0 = 0.05 + i * 0.5
        x1 = x0 + 0.4
        s.rect(x0, 0.05, x1, 0.32, 248, 60, 2)
        _glowstone(s, x0 + 0.06, 0.29, 0.18, rng)
        s.d.text(s.P(x0 + 0.13, 0.1), "12,400", font=f, fill=40)
        for j in range(2):
            s.line([(x0 + 0.13, 0.22 + j * 0.045), (x1 - 0.03, 0.22 + j * 0.045)], 120, 1.5)
        s.rect(x0, 0.4, x1, 0.94, 252, 60, 2)
        for j in range(5):
            s.line([(x0 + 0.03, 0.47 + j * 0.1), (x1 - 0.02, 0.47 + j * 0.1)], 215, 1)
        pts = [(x0 + 0.03 + t * (x1 - x0 - 0.05), 0.62 + (t ** 1.5 * 0.26 if drift else 0) + math.sin(t * 23 + i) * 0.008)
               for t in np.linspace(0, 1, 30)]
        s.line(pts, 30, 2.5)
    s.line([(0.455, 0.18), (0.53, 0.18)], 40, 3)
    s.poly([(0.53, 0.15), (0.56, 0.18), (0.53, 0.21)], 40)
    s.disc(0.5, 0.67, 0.07, None, 110, 3)


def _two_charts(s, rng):
    """Two charts of the same coast a century apart, side by side: the old one's fish marks, the new one's
    glowing water - some in the same bays, some gone, one new (the clue: the strange water moves)."""
    s.gradient(0, 1, 214, 200)
    bays = [0.18, 0.34, 0.5, 0.66, 0.82]
    old, new = (0, 1, 2, 3), (0, 2, 4)
    f = serif(s.h * 0.09, 900)
    for i, (x0, marks) in enumerate(((0.05, old), (0.53, new))):
        x1 = x0 + 0.42
        s.rect(x0, 0.04, x1, 0.96, 236 - i * 8, 80, 2)
        coast = [(x0 + 0.2 + math.sin(y * 19) * 0.035 + (0.05 if any(abs(y - b) < 0.04 for b in bays) else 0), y)
                 for y in np.linspace(0.12, 0.94, 60)]
        s.poly(coast + [(x1 - 0.01, 0.94), (x1 - 0.01, 0.12)], 198 - i * 8)
        s.line(coast, 60, 2)
        for j in range(4):
            s.line([(xx + 0.015 * j, yy) for xx, yy in coast[::6]], 175, 1)
        for b in marks:
            bx, by = x0 + 0.32, bays[b]
            if i == 0:
                _fish(s, bx, by, 0.04, 40)
            else:
                s.disc(bx, by, 0.045, 245, 30, 3)
                s.disc(bx, by, 0.014, 30)
        s.rect(x0 + 0.015, 0.05, x0 + 0.17, 0.15, 250, 60, 1)
        s.d.text(s.P(x0 + 0.025, 0.055), "舊圖" if i == 0 else "新圖", font=f, fill=30)


def _lake_surveys(s, rng):
    """Two surveys of one mountain lake ten years apart, the same shores on both: the unseasonable ice
    filling a bay in the first, shrunk there and turning up downstream on the river in the second (the
    clue: the strange water moves)."""
    s.gradient(0, 1, 216, 204)
    f = serif(s.h * 0.075, 900)
    lake = [(0.18, 0.2), (0.3, 0.12), (0.52, 0.16), (0.62, 0.3), (0.58, 0.52), (0.66, 0.66), (0.52, 0.74),
            (0.34, 0.7), (0.22, 0.56), (0.12, 0.38)]

    def ice(pts):
        s.poly(pts, 246, 40, 2)
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        for k in range(14):
            t = min(xs) + (max(xs) - min(xs)) * k / 13
            s.line([(t, min(ys)), (t + 0.06, max(ys))], 120, 1)
    for i, (x0, label) in enumerate(((0.04, "十年前"), (0.52, "本年"))):
        def P(x, y):
            return (x0 + x * 0.44, 0.06 + y * 0.9)
        s.rect(x0, 0.04, x0 + 0.44, 0.96, 236, 80, 2)
        for mx in (0.1, 0.3, 0.75, 0.88):
            s.poly([P(mx - 0.08, 0.14), P(mx, 0.03), P(mx + 0.08, 0.14)], 150, 60, 1.5)
        s.line([P(0.6, 0.68), P(0.72, 0.8), P(0.8, 0.92), P(0.95, 0.99)], 160, 7)
        s.poly([P(x, y) for x, y in lake], 176, 50, 2)
        for j in range(5):
            s.line([P(0.24, 0.3 + j * 0.08), P(0.5, 0.3 + j * 0.08)], 196, 1)
        if i == 0:
            ice([P(0.18, 0.21), P(0.3, 0.13), P(0.5, 0.17), P(0.52, 0.34), P(0.3, 0.38), P(0.15, 0.34)])
        else:
            ice([P(0.24, 0.2), P(0.32, 0.15), P(0.42, 0.18), P(0.38, 0.26), P(0.26, 0.27)])
            ice([P(0.7, 0.77), P(0.78, 0.82), P(0.86, 0.94), P(0.78, 0.94), P(0.7, 0.85)])
        s.rect(x0 + 0.015, 0.05, x0 + 0.2, 0.15, 250, 60, 1)
        s.d.text(s.P(x0 + 0.025, 0.055), label, font=f, fill=30)


def ty_map(s, era, rng, note=""):
    # (a picture that's itself the clue: two stations' books that agree, their clocks that don't; two
    # charts of one coast whose strange water has moved)
    if "曲線" in note:
        _ledger_chart(s, rng)
        return
    if "結冰" in note:
        _lake_surveys(s, rng)
        return
    if "兩張" in note:
        _two_charts(s, rng)
        return
    s.gradient(0, 1, 160, 140)
    s.rect(0.06, 0.08, 0.94, 0.92, 232, 80, 3)
    for _ in range(4):
        s.oval(0.2 + rng.random() * 0.6, 0.25 + rng.random() * 0.5, 0.1 + rng.random() * 0.1, 0.06 + rng.random() * 0.08, 190, 90, 2)
    x, y, r = 0.82, 0.78, 0.09
    for j in range(8):
        a = j * math.pi / 4
        ln = r if j % 2 == 0 else r * 0.5
        s.line([(x, y), (x + math.cos(a) * ln * s.h / s.w, y + math.sin(a) * ln)], 60, 2)
    for j in range(5):
        s.line([(0.1, 0.15 + j * 0.17), (0.9, 0.15 + j * 0.17)], 210, 1)
    s.line([(0.3, 0.6), (0.5, 0.45), (0.7, 0.5)], 60, 2)


def _lighthouse_dragon(s, rng):
    """A night off the Devon coast in 1759: far out on its reef the new stone lighthouse, tapered like a
    tree trunk, its lantern of candles shining; in the foreground a fishing boat with only one small lamp
    left lit, the fishermen dimming it; over the water a dragon circling where the lights are (the clue:
    the dragon comes toward lamps and fires and goes off when they are put out - the shore folk think the
    light angers it). Drawn in strong lights and darks so it survives the engraved page, laid out for the
    newspaper's wide, low frame."""
    k = s.h / s.w
    s.gradient(0, 0.62, 120, 168)
    s.rect(0, 0.62, 1, 1, 96)
    for j in range(9):
        y = 0.65 + j * 0.04
        x0 = (j * 0.137) % 0.3
        while x0 < 1:
            s.line([(x0, y), (x0 + 0.08, y + 0.004)], 170, 2.5)
            x0 += 0.17
    # (the reef and the tapered stone tower on it, its lantern of candles alight)
    s.poly([(0.66, 0.66), (0.7, 0.6), (0.76, 0.58), (0.86, 0.59), (0.92, 0.63), (0.95, 0.67)], 60, 20, 2)
    # (the beams as pale wedges and a white halo, since thin light lines vanish into the engraver's hatching)
    for x1, y0, y1 in ((0.5, 0.1, 0.2), (1.0, 0.12, 0.22)):
        s.poly([(0.8, 0.16), (x1, y0), (x1, y1), (0.8, 0.18)], 238)
    s.disc(0.8, 0.17, 0.1, 246)
    s.disc(0.8, 0.17, 0.06, 252)
    s.poly([(0.77, 0.6), (0.83, 0.6), (0.815, 0.22), (0.785, 0.22)], 226, 20, 2.5)
    for j in range(7):
        y = 0.28 + j * 0.05
        w = 0.015 + (y - 0.22) / 0.38 * 0.015
        s.line([(0.8 - w, y), (0.8 + w, y)], 90, 1.5)
    s.rect(0.785, 0.14, 0.815, 0.22, 250, 20, 2.5)
    for x in (0.795, 0.805):
        s.line([(x, 0.14), (x, 0.22)], 60, 1.5)
    s.poly([(0.78, 0.14), (0.82, 0.14), (0.8, 0.1)], 60, 20, 2)
    # (the dragon circling over the water toward the lights, a curve of its path behind it)
    arc = [(0.47 + 0.16 * math.cos(t) * k * 2.5, 0.27 + 0.1 * math.sin(t)) for t in np.linspace(0.3, 2.6, 14)]
    for i in range(0, len(arc) - 1, 2):
        s.line([arc[i], arc[i + 1]], 230, 2)
    _dragon(s, 0.5, 0.22, 0.13, 30)
    # (the fishing boat in front, one small lamp left alight, the fishermen putting it out)
    s.poly([(0.06, 0.8), (0.4, 0.8), (0.36, 0.88), (0.1, 0.88)], 50, 20, 2)
    s.line([(0.2, 0.8), (0.2, 0.5)], 40, 4)
    s.poly([(0.205, 0.52), (0.33, 0.76), (0.205, 0.76)], 200, 30, 2)
    s.disc(0.36, 0.735, 0.045, 236)
    s.rect(0.352, 0.72, 0.368, 0.755, 252, 30, 1.5)
    s.person(0.13, 0.8, 0.22, 35)
    s.person(0.29, 0.8, 0.22, 35, arm=(0.352, 0.74))


def _sync_room(s, rng):
    """The emergency centre of the time network in the winter of 2071, the night the full-network
    synchronous start is announced: a great clock on the wall with a marked place at three seventeen and a
    card under it giving the planned time - its hands showing another hour, for the start has not happened
    - a wall map of districts with station after station crossed through as each is cut off, and on the
    long table the synchronisation sheets and stacks of paper reports; staff checking the list of stations
    still to be cut off (the clue: people preparing in earnest to repair, sure of tomorrow - the clocks of
    the north had already stopped at three seventeen). Laid out for the newspaper's wide, low frame, the
    signs drawn large so the halftone keeps them."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 212)
    s.rect(0, 0.82, 1, 1, 170)
    # (the wall map of districts, stations crossed through as each is cut off)
    s.rect(0.03, 0.05, 0.4, 0.56, 244, 30, 2.5)
    s.poly([(0.06, 0.2), (0.15, 0.1), (0.27, 0.13), (0.37, 0.09), (0.38, 0.3), (0.33, 0.5), (0.2, 0.52), (0.08, 0.45)],
           226, 60, 2)
    s.line([(0.15, 0.1), (0.2, 0.52)], 120, 1.5)
    s.line([(0.06, 0.3), (0.38, 0.28)], 120, 1.5)
    for i, (x, y) in enumerate(((0.11, 0.2), (0.17, 0.38), (0.24, 0.2), (0.3, 0.42), (0.34, 0.17), (0.12, 0.42),
                                (0.27, 0.3), (0.21, 0.47))):
        s.disc(x, y, 0.022, 60)
        if i % 3 != 2:
            s.line([(x - 0.012, y - 0.03), (x + 0.012, y + 0.03)], 20, 3)
            s.line([(x + 0.012, y - 0.03), (x - 0.012, y + 0.03)], 20, 3)
    # (the great clock, its hands on another hour, a mark at three seventeen and the planned time beneath)
    _clock(s, 0.56, 0.27, 0.22, 1, 5, face=246, ink=30)
    a = (3 + 17 / 60) / 12 * math.tau
    for r0, r1 in ((0.17, 0.215),):
        s.line([(0.56 + math.sin(a) * r0 * k, 0.27 - math.cos(a) * r0), (0.56 + math.sin(a) * r1 * k, 0.27 - math.cos(a) * r1)],
               20, 7)
    s.rect(0.47, 0.5, 0.65, 0.6, 250, 30, 2.5)
    s.d.text(s.P(0.483, 0.51), "預定 3:17", font=kai(s.h * 0.08, True), fill=15)
    s.rect(0.7, 0.05, 0.97, 0.18, 246, 30, 2.5)
    s.d.text(s.P(0.72, 0.065), "全網同步校正", font=kai(s.h * 0.085, True), fill=20)
    # (the staff: one pinning a cut-off on the map, one checking the list at the table, one with reports)
    s.person(0.43, 0.96, 0.5, 70, arm=(0.36, 0.36))
    s.person(0.79, 0.84, 0.44, 60, arm=(0.74, 0.64))
    s.person(0.92, 0.84, 0.42, 90, arm=(0.95, 0.6))
    s.rect(0.93, 0.55, 0.975, 0.6, 244, 30, 1.5)
    # (the long table: the synchronisation sheets, stacks of paper reports, the list being ticked)
    s.poly([(0.5, 0.64), (0.97, 0.64), (0.99, 0.8), (0.48, 0.8)], 150, 30, 2)
    s.rect(0.48, 0.8, 0.99, 0.85, 110, 30, 1.5)
    for i in range(3):
        x0 = 0.52 + i * 0.1
        s.rect(x0, 0.66, x0 + 0.085, 0.77, 248, 30, 1.5)
        for r in range(4):
            s.line([(x0 + 0.006, 0.685 + r * 0.022), (x0 + 0.079, 0.685 + r * 0.022)], 140, 1)
        for c in range(3):
            s.line([(x0 + 0.02 + c * 0.022, 0.672), (x0 + 0.02 + c * 0.022, 0.765)], 160, 1)
    for j in range(5):
        s.rect(0.83 - j * 0.002, 0.74 - j * 0.014, 0.9 - j * 0.002, 0.775 - j * 0.014, 244 - j * 8, 30, 1)
    s.rect(0.72, 0.665, 0.77, 0.77, 250, 30, 1.5)
    for r in range(4):
        y = 0.685 + r * 0.022
        s.line([(0.727, y), (0.735, y + 0.008), (0.745, y - 0.008)], 20, 2)


def ty_comms(s, era, rng, note=""):
    if "校正" in note or "切離" in note:
        # (the night the synchronous start is announced - the picture is the clue)
        _sync_room(s, rng)
        return
    (sc_telegraph if era in ("early", "industrial") else sc_web)(s, rng)


def _plate_dragon(s, fx, fy, size, fill, spines=False):
    """A dragon as a naturalist's plate would draw it, flying right: the long waving body, bat wings with
    their finger bones and scalloped membrane, legs tucked under, a spade at the tail, horns swept back -
    more drawn than the far-off silhouette the other pages use, because this page is the scholar's own
    study of the two kinds."""
    k = s.h / s.w
    pts = [(fx + (t - 0.5) * size * 2.6 * k, fy + math.sin(t * math.tau * 1.1) * size * 0.2) for t in np.linspace(0, 1, 26)]
    mx, my = pts[15]
    bx, by = pts[10]

    def wing(dx, dy, tone):
        S = (mx + dx * k, my + dy)
        E = (mx + (0.22 * size + dx) * k, my - 0.5 * size + dy)
        T = (mx + (-0.05 * size + dx) * k, my - 1.0 * size + dy)
        F1 = (mx + (-0.32 * size + dx) * k, my - 0.62 * size + dy)
        F2 = (mx + (-0.5 * size + dx) * k, my - 0.3 * size + dy)
        B = (bx + dx * k, by + dy)
        def mid(a, b, pull):
            return ((a[0] + b[0]) / 2 + pull * size * k, (a[1] + b[1]) / 2 + pull * size)
        s.poly([S, E, T, mid(T, F1, 0.07), F1, mid(F1, F2, 0.07), F2, mid(F2, B, 0.06), B], tone)
        for f in (T, F1, F2):
            s.line([E, f], max(0, fill - 20), max(1.5, size * 14))
        s.line([S, E], max(0, fill - 20), max(2.0, size * 22))

    wing(0.07 * size, -0.05 * size, min(255, fill + 45))
    for i in range(len(pts) - 1):
        taper = 1.0 - abs(i / 25.0 - 0.6) * 1.3
        s.line([pts[i], pts[i + 1]], fill, max(1.0, size * 70 * max(0.15, taper)))
    for j in (12, 18):
        x, y = pts[j]
        s.line([(x, y), (x + 0.04 * size * k, y + 0.16 * size), (x + 0.09 * size * k, y + 0.18 * size)], fill, max(1.5, size * 16))
    tx, ty = pts[0]
    s.poly([(tx, ty), (tx - 0.12 * size * k, ty - 0.08 * size), (tx - 0.16 * size * k, ty + 0.02 * size),
            (tx - 0.1 * size * k, ty + 0.1 * size)], fill)
    hx, hy = pts[-1]
    s.poly([(hx - 0.04 * size * k, hy - size * 0.1), (hx + size * 0.38 * k, hy - size * 0.02), (hx + size * 0.34 * k, hy + size * 0.06),
            (hx - 0.04 * size * k, hy + size * 0.09)], fill)
    s.line([(hx + size * 0.04 * k, hy - size * 0.08), (hx - size * 0.18 * k, hy - size * 0.24)], fill, max(1.5, size * 14))
    s.line([(hx + size * 0.12 * k, hy - size * 0.06), (hx - size * 0.06 * k, hy - size * 0.26)], fill, max(1.5, size * 12))
    if spines:
        for i in range(3, 24, 2):
            (ax, ay), (cx, cy) = pts[i], pts[i + 1]
            taper = 1.0 - abs(i / 25.0 - 0.6) * 1.3
            top = size * 0.09 * max(0.15, taper)
            s.poly([(ax, ay - top * 0.6), ((ax + cx) / 2, (ay + cy) / 2 - top * 1.6), (cx, cy - top * 0.6)], fill)
    wing(0.0, 0.0, fill)


def _two_dragons(s, rng):
    """A local scholar's plate of the Carpathian sightings in 1837, two panels side by side: on the left the
    smaller red one, low over a village of lit cottages, its circling path dotted round it; on the right
    the huge dark old one passing slowly over an old altar on its knoll and the ridge of the abandoned mine;
    each panel named underneath, because the engraving cannot show the colour (the clue: two kinds, one
    drawn to the lights and voices, one keeping to the old altars and mines - and neither harming anyone).
    The red one is drawn circling, not diving at anyone; the black one only flying. Laid out for the
    newspaper's wide, low frame."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 238)
    # (left panel: the village at dusk, the windows lit, the small red dragon circling low over the roofs)
    L0, L1 = 0.02, 0.49
    s.gradient(0.04, 0.72, 214, 200)
    s.rect(L0, 0.72, L1, 0.86, 186)
    for j in range(4):
        x = 0.05 + j * 0.11
        base = 0.84 - (j % 2) * 0.03
        s.rect(x, base - 0.13, x + 0.08, base, 210, 30, 1.5)
        s.poly([(x - 0.008, base - 0.13), (x + 0.04, base - 0.21), (x + 0.088, base - 0.13)], 140, 30, 1.5)
        s.glow(x + 0.04, base - 0.07, 0.08, 248)
        s.rect(x + 0.015, base - 0.1, x + 0.035, base - 0.06, 252, 30, 1)
        s.rect(x + 0.05, base - 0.1, x + 0.068, base - 0.06, 252, 30, 1)
    s.person(0.46, 0.86, 0.1, 50, arm=(0.43, 0.76))
    cx, cy = 0.25, 0.38
    for i in range(18):
        a0, a1 = i / 18 * math.tau, (i + 0.5) / 18 * math.tau
        s.line([(cx + math.cos(a0) * 0.17, cy + math.sin(a0) * 0.13), (cx + math.cos(a1) * 0.17, cy + math.sin(a1) * 0.13)], 60, 2)
    s.poly([(cx - 0.17 + 0.012, cy - 0.01), (cx - 0.17, cy + 0.03), (cx - 0.17 - 0.012, cy - 0.01)], 60)
    _plate_dragon(s, cx + 0.02, cy - 0.06, 0.12, 85)
    # (right panel: the old altar on its knoll, the mine on the ridge, the huge black dragon passing over)
    R0, R1 = 0.51, 0.98
    s.rect(R0, 0.04, R1, 0.86, 222)
    s.poly([(R0, 0.66), (0.58, 0.5), (0.66, 0.56), (0.76, 0.4), (0.86, 0.48), (R1, 0.44), (R1, 0.72), (R0, 0.72)], 168, 90, 1)
    s.oval(0.86, 0.6, 0.055, 0.06, 30)
    s.rect(0.86 - 0.055 * k, 0.6, 0.86 + 0.055 * k, 0.66, 30)
    for dx in (-0.06, 0.06):
        s.line([(0.86 + dx * k, 0.55), (0.86 + dx * k, 0.66)], 90, 3)
    s.line([(0.86 - 0.07 * k, 0.55), (0.86 + 0.07 * k, 0.55)], 90, 3)
    s.poly([(0.89, 0.66), (0.95, 0.64), (0.98, 0.72), (0.88, 0.72)], 140, 70, 1)
    s.rect(R0, 0.72, R1, 0.86, 178)
    s.poly([(0.53, 0.86), (0.58, 0.76), (0.68, 0.76), (0.73, 0.86)], 160, 70, 1)
    s.rect(0.59, 0.69, 0.67, 0.77, 196, 30, 2)
    s.rect(0.58, 0.67, 0.68, 0.7, 150, 30, 2)
    _carved_fish(s, 0.63, 0.735, 0.02, 0.012, 230, 30)
    _plate_dragon(s, 0.73, 0.36, 0.26, 20, spines=True)
    # (the frames and the two names underneath)
    s.rect(L0, 0.04, L1, 0.86, None, 30, 3)
    s.rect(R0, 0.04, R1, 0.86, None, 30, 3)
    s.rect(0, 0.86, 1, 1, 238)
    s.d.text(s.P(0.14, 0.87), "其一　赤色", font=kai(s.h * 0.115, True), fill=10)
    s.d.text(s.P(0.63, 0.87), "其二　深黑", font=kai(s.h * 0.115, True), fill=10)


def _fish_cart_dragon(s, rng):
    """A Balkan mountain pass in 1678: the road climbing from the lake through the notch between two ridges,
    a horse-drawn wagon loaded with water barrels on it, the backs of the glowing fish showing at the barrel
    mouths, the driver up front and a second man walking alongside looking back; behind them, low over the
    ridge they have come across, the dragon following (the clue: it is the fish - carried off from their
    lake - that it follows; once they were tipped into the stream it turned back). Only the cart and the
    dragon behind it: no dragon at the fish, no one hurt. Laid out for the newspaper's wide, low frame, the
    fish drawn as pale shapes in pale water so the engraving keeps them."""
    k = s.h / s.w
    s.gradient(0, 0.62, 226, 206)
    # (the two ridges with the pass between, the road climbing up through it)
    s.poly([(0, 0.6), (0.12, 0.36), (0.22, 0.3), (0.36, 0.42), (0.48, 0.5), (0.6, 0.6), (0.6, 1), (0, 1)], 178, 90, 1)
    s.poly([(0.6, 0.6), (0.7, 0.42), (0.82, 0.24), (0.92, 0.32), (1, 0.3), (1, 1), (0.6, 1)], 162, 90, 1)
    s.rect(0, 0.84, 1, 1, 190)
    s.poly([(0.0, 0.98), (0.2, 0.92), (0.45, 0.86), (0.62, 0.62), (0.66, 0.62), (0.55, 0.86), (0.3, 0.96), (0.06, 1.0)], 206, 90, 1)
    for j in range(5):
        x = 0.03 + j * 0.05
        s.line([(x, 0.9 - j * 0.01), (x + 0.015, 0.84 - j * 0.01)], 90, 1.5)
    # (the dragon, low over the ridge behind them, following)
    _plate_dragon(s, 0.2, 0.3, 0.12, 55)
    # (the wagon and its barrels, the glowing fish at the barrel mouths)
    wx0, wx1, wy = 0.4, 0.62, 0.72
    s.rect(wx0, wy - 0.06, wx1, wy, 150, 40, 2)
    for bx in (0.425, 0.475, 0.525, 0.575):
        s.rect(bx - 0.02, wy - 0.2, bx + 0.02, wy - 0.06, 196, 40, 1.5)
        for hy in (wy - 0.17, wy - 0.09):
            s.line([(bx - 0.02, hy), (bx + 0.02, hy)], 60, 2)
        s.glow(bx, wy - 0.21, 0.08, 252)
        s.oval(bx, wy - 0.2, 0.05, 0.016, 246, 40, 1)
        s.poly([(bx - 0.012, wy - 0.2), (bx, wy - 0.215), (bx + 0.012, wy - 0.2), (bx, wy - 0.193)], 252, 60, 1)
    for wxc in (0.44, 0.59):
        s.disc(wxc, wy + 0.03, 0.05, 210, 40, 2.5)
        for a in range(4):
            ang = a * math.pi / 4
            s.line([(wxc - math.cos(ang) * 0.05 * k, wy + 0.03 - math.sin(ang) * 0.05),
                    (wxc + math.cos(ang) * 0.05 * k, wy + 0.03 + math.sin(ang) * 0.05)], 60, 1.5)
    # (the shafts and the horse pulling up toward the pass, the driver on the box)
    s.line([(wx1, wy - 0.03), (0.69, wy - 0.06)], 60, 2.5)
    hx, hy = 0.745, wy - 0.075
    s.line([(hx - 0.085 * k, hy - 0.01), (hx - 0.12 * k, hy + 0.07)], 90, 3)
    for dx in (-0.065, -0.04, 0.045, 0.07):
        s.line([(hx + dx * k, hy + 0.02), (hx + dx * k + 0.004, hy + 0.12)], 60, 3)
    s.oval(hx, hy, 0.09, 0.042, 120, 40, 1.5)
    s.poly([(hx + 0.06 * k, hy - 0.03), (hx + 0.1 * k, hy - 0.12), (hx + 0.145 * k, hy - 0.115), (hx + 0.11 * k, hy + 0.0)], 120, 40, 1.5)
    s.poly([(hx + 0.1 * k, hy - 0.125), (hx + 0.2 * k, hy - 0.075), (hx + 0.19 * k, hy - 0.05), (hx + 0.125 * k, hy - 0.085)], 120, 40, 1.5)
    s.poly([(hx + 0.105 * k, hy - 0.12), (hx + 0.11 * k, hy - 0.15), (hx + 0.125 * k, hy - 0.125)], 120, 40, 1)
    s.line([(hx + 0.07 * k, hy - 0.035), (hx + 0.1 * k, hy - 0.115)], 50, 3)
    s.person(0.63, wy - 0.06, 0.14, 50)
    # (the man walking alongside, turned to look back at it)
    s.person(0.36, 0.86, 0.2, 45, arm=(0.3, 0.6))


def ty_dragon(s, era, rng, note=""):
    if "木桶" in note:
        # (the dragon following the cart of glowing fish - the picture is the clue)
        _fish_cart_dragon(s, rng)
        return
    if "雙幅" in note:
        # (the two kinds of dragon side by side - the picture is the clue)
        _two_dragons(s, rng)
        return
    if "燈塔" in note:
        # (the dragon circling the lights at sea - the picture is the clue)
        _lighthouse_dragon(s, rng)
        return
    if any(w in note for w in ("港", "商船")):
        # (the ships it followed: a harbour, the dragon over it)
        ty_harbor(s, era, rng)
        _dragon(s, 0.6, 0.2, 0.12, 40)
        return
    _sky_ground(s, 0.7, (215, 195), 165)
    # (now that only a few pages have a picture, each dragon one shows what its words say the dragon flew
    # past and toward: a camp of tents under it, a ferry stone's station lit up where it's heading, the
    # harbour above)
    if any(w in note for w in ("帳篷", "安置")):
        _buildings(s, era, 0.7, rng, x0=0.0, x1=0.55, tone=185, tall=0.16)
        for j in range(6):
            x, y = 0.07 + j * 0.115, 0.84 + (j % 2) * 0.05
            s.poly([(x - 0.05, y), (x, y - 0.08), (x + 0.05, y)], 120 - (j % 2) * 25)
            s.line([(x, y - 0.08), (x, y)], 60, 1.5)
    elif any(w in note for w in ("城市", "高樓", "設施", "站")) or era in ("modern", "future"):
        _buildings(s, era, 0.7, rng, tone=150, tall=0.32)
    else:
        _mountains(s, 0.7, 150, rng, 3, 0.3)
        for j in range(5):
            y = 0.74 + j * 0.05
            s.line([(0, y), (1, y + 0.02)], 140, 2)
    if "渡石" in note:
        _glowstone(s, 0.88, 0.72, 0.3, rng)
    _dragon(s, 0.55, 0.24, 0.13, 40)
    for j in range(3):
        s.person(0.12 + j * 0.05, 0.92, 0.18, 55, arm=(0.2 + j * 0.05, 0.75) if j == 0 else None)


def _sister_chapels(s, rng):
    """A table in an Andean mountain village in 1773: two pencil sketches, one of each village chapel, each
    with its faintly glowing stone on a plinth by the door - the two stones cut from the same vein and sent
    to the two villages - and in front of them the night watchman's open book and the letter that came from
    the other village, both written up for the same night and both underlined (the clue: the two stones
    brightened on the same night, days apart by road, and only the letters showed it). No line or beam
    between the stones - the sketches are apart, the pages are what match. Laid out for the newspaper's
    wide, low frame, the pages pale so the engraving keeps the writing."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 196)
    for j in range(7):
        y = 0.08 + j * 0.14
        s.line([(0, y), (1, y + 0.02)], 178, 1.5)
    # (the two sketches, one chapel each, its stone by the door)
    for x0, y0, tower, label in ((0.03, 0.03, False, "上村小堂"), (0.34, 0.045, True, "下村小堂")):
        x1, y1 = x0 + 0.28, y0 + 0.58
        s.rect(x0, y0, x1, y1, 252, 50, 2)
        s.poly([(x0 + 0.01, y0 + 0.34), (x0 + 0.08, y0 + 0.16), (x0 + 0.14, y0 + 0.26), (x0 + 0.21, y0 + 0.12),
                (x1 - 0.01, y0 + 0.3), (x1 - 0.01, y0 + 0.4), (x0 + 0.01, y0 + 0.4)], 222, 120, 1)
        s.line([(x0 + 0.01, y0 + 0.44), (x1 - 0.01, y0 + 0.44)], 90, 1.5)
        cx0, cx1 = x0 + 0.04, x0 + 0.15
        s.rect(cx0, y0 + 0.22, cx1, y0 + 0.44, 232, 30, 2)
        s.poly([(cx0 - 0.008, y0 + 0.22), ((cx0 + cx1) / 2, y0 + 0.15), (cx1 + 0.008, y0 + 0.22)], 200, 30, 2)
        if tower:
            s.rect(cx1 - 0.035, y0 + 0.09, cx1, y0 + 0.22, 232, 30, 2)
            s.poly([(cx1 - 0.04, y0 + 0.09), (cx1 - 0.0175, y0 + 0.05), (cx1 + 0.005, y0 + 0.09)], 200, 30, 1.5)
            s.rect(cx1 - 0.026, y0 + 0.12, cx1 - 0.009, y0 + 0.16, 70)
        else:
            s.rect((cx0 + cx1) / 2 - 0.018, y0 + 0.1, (cx0 + cx1) / 2 + 0.018, y0 + 0.16, 232, 30, 2)
            s.rect((cx0 + cx1) / 2 - 0.009, y0 + 0.115, (cx0 + cx1) / 2 + 0.009, y0 + 0.15, 70)
        s.poly([((cx0 + cx1) / 2 - 0.02, y0 + 0.44), ((cx0 + cx1) / 2 - 0.02, y0 + 0.36),
                ((cx0 + cx1) / 2, y0 + 0.33), ((cx0 + cx1) / 2 + 0.02, y0 + 0.36), ((cx0 + cx1) / 2 + 0.02, y0 + 0.44)], 60)
        # (the stone on its plinth by the door, glowing)
        sx = x0 + 0.21
        s.rect(sx - 0.03, y0 + 0.38, sx + 0.03, y0 + 0.44, 190, 30, 1.5)
        s.glow(sx, y0 + 0.3, 0.16, 252)
        s.disc(sx, y0 + 0.3, 0.07, 250)
        _glowstone(s, sx, y0 + 0.38, 0.15, rng, tone=200)
        s.d.text(s.P(x0 + 0.035, y0 + 0.45), label, font=kai(s.h * 0.1, True), fill=10)
    # (the letter from the other village, the night written in it underlined, the seal at its foot)
    s.rect(0.66, 0.08, 0.97, 0.94, 252, 40, 2)
    for j in range(3):
        y = 0.14 + j * 0.06
        s.line([(0.69, y), (0.94 - (j % 2) * 0.04, y)], 120, 2)
    s.d.text(s.P(0.685, 0.31), "十月十四夜", font=kai(s.h * 0.115, True), fill=10)
    s.line([(0.685, 0.46), (0.95, 0.46)], 10, 4)
    s.d.text(s.P(0.685, 0.49), "石光亦盛", font=kai(s.h * 0.115, True), fill=10)
    for j in range(2):
        y = 0.66 + j * 0.06
        s.line([(0.69, y), (0.93 - j * 0.05, y)], 120, 2)
    s.disc(0.9, 0.84, 0.05, 90, 30, 2)
    # (the watchman's book open in front, the same night written in it and underlined)
    s.poly([(0.06, 0.69), (0.33, 0.655), (0.6, 0.69), (0.6, 0.995), (0.33, 0.97), (0.06, 0.995)], 252, 40, 2)
    s.line([(0.33, 0.655), (0.33, 0.97)], 60, 2)
    for j in range(4):
        y = 0.75 + j * 0.06
        s.line([(0.09, y), (0.3, y - 0.01)], 130, 1.5)
    s.d.text(s.P(0.345, 0.685), "十月十四夜", font=kai(s.h * 0.1, True), fill=10)
    s.line([(0.345, 0.815), (0.59, 0.815)], 10, 4)
    s.d.text(s.P(0.345, 0.84), "石光忽盛", font=kai(s.h * 0.1, True), fill=10)
    # (the quill laid across)
    s.line([(0.6, 0.98), (0.66, 0.62)], 50, 2.5)
    s.poly([(0.655, 0.66), (0.675, 0.56), (0.67, 0.68)], 120, 40, 1)


def ty_glowstone(s, era, rng, note=""):
    if "守夜簿" in note:
        # (the two chapels' stones and the two pages for the same night - the picture is the clue)
        _sister_chapels(s, rng)
        return
    if any(w in note for w in ("攝影", "照片")):
        _stone_photos(s, rng)
        return
    _sky_ground(s, 0.78, (212, 196), 170)
    _glowstone(s, 0.5, 0.82, 0.55, rng)
    for _ in range(30):
        x = rng.random()
        s.line([(x, 0.9), (x + (rng.random() - 0.5) * 0.02, 0.84)], 120, 1)


def ty_animals(s, era, rng):
    _sky_ground(s, 0.7, (226, 210), 182)
    for j in range(2):
        x = 0.25 + j * 0.3
        s.oval(x, 0.72, 0.09, 0.05, 90)
        s.disc(x - 0.08 * s.h / s.w * 1.2, 0.64, 0.035, 90)
        for d in (-0.05, 0.05):
            s.line([(x + d * s.h / s.w, 0.75), (x + d * s.h / s.w, 0.86)], 90, 3)
    for j in range(6):
        s.bird(0.6 + j * 0.06, 0.18 + (j % 2) * 0.05, 0.025, 60)
    s.oval(0.82, 0.84, 0.05, 0.08, 40)
    s.disc(0.82, 0.74, 0.04, 40)


def _lake_records(s, rng):
    """A lakeside research station in 2028: on the desk a row of photographs of the same stretch of shore
    taken in different years - the same tree and boathouse each time, the water standing at a different
    height in each - with the year under each, and beside them the hand-drawn water-level sheets; through
    the window the lake itself, fishing boats out on it as on any day (the clue: the long records are now
    open and complete in places, yet the odd years still share no common cause - and the photographs are
    ordinary photographs of different years, not the past showing through). Laid out for the newspaper's
    wide, low frame."""
    k = s.h / s.w
    s.rect(0, 0, 1, 1, 214)
    # (the window onto the lake, boats out on it)
    s.rect(0.62, 0.05, 0.97, 0.47, 236, 30, 2.5)
    s.rect(0.625, 0.27, 0.965, 0.465, 150)
    s.poly([(0.625, 0.27), (0.7, 0.2), (0.78, 0.24), (0.86, 0.18), (0.965, 0.25), (0.965, 0.27)], 176)
    for j in range(6):
        y = 0.3 + j * 0.028
        s.line([(0.63 + (j % 2) * 0.02, y), (0.96, y)], 176, 1)
    for x, y in ((0.7, 0.36), (0.86, 0.42)):
        s.poly([(x - 0.04, y), (x + 0.04, y), (x + 0.03, y + 0.025), (x - 0.03, y + 0.025)], 60, 30, 1.5)
        s.person(x - 0.01, y + 0.002, 0.07, 50)
    s.line([(0.795, 0.05), (0.795, 0.47)], 30, 3)
    s.line([(0.62, 0.16), (0.97, 0.16)], 30, 3)
    s.rect(0.61, 0.47, 0.98, 0.5, 176, 30, 1.5)
    # (on the wall, the long hand-drawn chart of the lake's level over the years)
    s.rect(0.04, 0.07, 0.5, 0.44, 248, 30, 2.5)
    s.d.text(s.P(0.06, 0.09), "歷年水位紀錄", font=kai(s.h * 0.075, True), fill=25)
    for j in range(4):
        y = 0.2 + j * 0.06
        s.line([(0.06, y), (0.48, y)], 200, 1)
    for j in range(8):
        x = 0.06 + j * 0.06
        s.line([(x, 0.19), (x, 0.4)], 214, 1)
    pts = [(0.06 + j * 0.0105, 0.3 + 0.05 * math.sin(j * 0.55) * (1.6 if j in (11, 12, 27, 28, 29) else 0.6))
           for j in range(41)]
    s.line(pts, 30, 2.5)
    for x0 in (0.165, 0.34):
        s.rect(x0, 0.19, x0 + 0.03, 0.4, None, 90, 1.5)
    # (the researcher behind the desk, holding one photograph up to compare)
    s.person(0.53, 0.86, 0.46, 62, arm=(0.575, 0.43))
    s.rect(0.56, 0.35, 0.6, 0.43, 244, 30, 1.5)
    # (the desk, its top seen from above)
    s.poly([(0.02, 0.58), (0.98, 0.58), (1.0, 0.93), (0.0, 0.93)], 156, 30, 2)
    s.rect(0.0, 0.93, 1.0, 0.97, 110, 30, 1.5)
    # (the row of photographs of one shore in different years: the shore, boathouse and tree the same in
    # each, the water standing at a different height on the gauge post)
    for i, (year, water) in enumerate((("1986", 0.76), ("1995", 0.79), ("2011", 0.75), ("2028", 0.8))):
        x0 = 0.04 + i * 0.105
        s.rect(x0, 0.6, x0 + 0.09, 0.9, 250, 30, 2)
        s.rect(x0 + 0.008, 0.615, x0 + 0.082, 0.835, 206)
        s.rect(x0 + 0.008, 0.72, x0 + 0.082, 0.74, 150)
        s.rect(x0 + 0.008, water, x0 + 0.082, 0.835, 92)
        s.rect(x0 + 0.045, 0.675, x0 + 0.07, 0.72, 70)
        s.poly([(x0 + 0.042, 0.675), (x0 + 0.0575, 0.65), (x0 + 0.073, 0.675)], 70)
        s.line([(x0 + 0.022, 0.72), (x0 + 0.022, 0.68)], 60, 2.5)
        s.disc(x0 + 0.022, 0.665, 0.022, 90)
        s.rect(x0 + 0.072, 0.735, x0 + 0.077, 0.83, 240, 30, 1)
        for j in range(4):
            s.line([(x0 + 0.072, 0.75 + j * 0.02), (x0 + 0.077, 0.75 + j * 0.02)], 30, 1)
        s.d.text(s.P(x0 + 0.014, 0.838), year, font=serif(s.h * 0.055, 800), fill=20)
    # (the hand-drawn water-level sheets)
    for i, x0 in enumerate((0.47, 0.56)):
        s.rect(x0, 0.62 + i * 0.02, x0 + 0.08, 0.88 + i * 0.01, 250, 30, 2)
        for j in range(5):
            y = 0.66 + i * 0.02 + j * 0.04
            s.line([(x0 + 0.008, y), (x0 + 0.072, y)], 190, 1)
        pts = [(x0 + 0.01 + j * 0.012, 0.76 + i * 0.02 - 0.04 * math.sin(j * 1.1 + i)) for j in range(6)]
        s.line(pts, 30, 2.5)
    s.rect(0.7, 0.64, 0.82, 0.86, 120, 30, 2)
    s.rect(0.71, 0.65, 0.81, 0.85, 160)
    s.line([(0.76, 0.64), (0.76, 0.86)], 30, 1.5)


def _carp(s, fx, fy, size, fill, spots=False):
    """A carp from above, swimming left: the long body, the fins, the forked tail; the old one's back
    patterned with dark patches."""
    k = s.h / s.w
    s.poly([(fx + size * 1.4 * k, fy), (fx + size * 2.1 * k, fy - size * 0.45), (fx + size * 2.0 * k, fy),
            (fx + size * 2.1 * k, fy + size * 0.45)], fill, 40, 1)
    for sgn in (-1, 1):
        s.poly([(fx - size * 0.4 * k, fy + sgn * size * 0.25), (fx - size * 0.2 * k, fy + sgn * size * 0.7),
                (fx + size * 0.1 * k, fy + sgn * size * 0.25)], fill, 40, 1)
    s.oval(fx, fy, size * 1.5, size * 0.38, fill, 40, 1)
    if spots:
        for dx, dy, r in ((-0.6, -0.05, 0.16), (-0.1, 0.06, 0.2), (0.45, -0.04, 0.15), (0.85, 0.05, 0.1)):
            s.oval(fx + dx * size * k, fy + dy * size, r * size * 1.3, r * size, 95)
    s.disc(fx - size * 1.25 * k, fy - size * 0.1, size * 0.06, 30)


def _old_carp_pond(s, rng):
    """A temple's stone fish pond on a summer night in 1963: under the eave of the hall and beside the stone
    lantern, the one old carp in the water glowing steadily along its back, its patches plain, and the
    young carp put in these last years swimming round it unlit; on the pond's stone edge the keeper's
    notebook lies open - the same back pattern drawn on both pages in different hands - on two older
    books from the keepers before (the clue: only the oldest fish holds the light). An ordinary pond and an
    ordinary fish - no faces, no pictures in the water. Laid out for the newspaper's wide, low frame,
    the young fish dark on mid-grey water and the old one pale, so the halftone keeps both."""
    k = s.h / s.w
    s.gradient(0, 0.32, 130, 108)
    # (the hall's eave across the top, the stone lantern at the back)
    s.poly([(0, 0.0), (0.62, 0.0), (0.66, 0.06), (0.58, 0.1), (0.3, 0.12), (0, 0.11)], 35)
    s.rect(0.06, 0.11, 0.08, 0.3, 50)
    s.rect(0.5, 0.1, 0.52, 0.3, 50)
    s.rect(0.66, 0.24, 0.7, 0.32, 120, 40, 1.5)
    s.poly([(0.64, 0.24), (0.68, 0.17), (0.72, 0.24)], 130, 40, 1.5)
    s.rect(0.67, 0.2, 0.69, 0.23, 210)
    # (the stone edge and the water)
    s.rect(0, 0.3, 1, 1, 168)
    for j in range(9):
        x = j * 0.12
        s.rect(x, 0.3, x + 0.115, 0.36, 176 - (j % 2) * 14, 70, 1)
    s.poly([(0.03, 0.38), (0.72, 0.38), (0.75, 0.42), (0.75, 0.94), (0.72, 0.97), (0.03, 0.97), (0.01, 0.93), (0.01, 0.42)], 122, 70, 2)
    for j in range(7):
        y = 0.46 + j * 0.075
        x0 = 0.05 + (j % 3) * 0.08
        s.line([(x0, y), (x0 + 0.12, y - 0.006)], 134, 1.5)
    # (the young carp, unlit, round it)
    for fx, fy, sz in ((0.13, 0.48, 0.04), (0.6, 0.5, 0.045), (0.16, 0.84, 0.042), (0.58, 0.86, 0.04), (0.66, 0.68, 0.036)):
        _carp(s, fx, fy, sz, 62)
    # (the old carp, its back glowing steadily)
    s.glow(0.38, 0.66, 0.3, 236)
    _carp(s, 0.36, 0.66, 0.11, 222, spots=True)
    # (the keeper's notebook open on the edge, the same back drawn on both pages, the older books beneath)
    s.rect(0.775, 0.66, 0.995, 0.98, 150, 40, 1.5)
    s.rect(0.78, 0.62, 0.99, 0.94, 190, 40, 1.5)
    s.poly([(0.77, 0.5), (0.88, 0.47), (0.99, 0.5), (0.99, 0.9), (0.88, 0.87), (0.77, 0.9)], 242, 40, 2)
    s.line([(0.88, 0.47), (0.88, 0.87)], 90, 1.5)
    for cx, tone in ((0.825, 60), (0.935, 90)):
        s.oval(cx, 0.6, 0.05, 0.022, 242, tone, 2)
        for dx, r in ((-0.016, 0.009), (0.0, 0.011), (0.016, 0.008)):
            s.oval(cx + dx, 0.6, r * 1.3, r, tone)
        for j in range(3):
            y = 0.7 + j * 0.05
            s.line([(cx - 0.04, y), (cx + 0.04 - j * 0.01, y)], 120, 2)


def ty_lake(s, era, rng, note=""):
    if "老鯉" in note:
        # (the one old carp glowing among the young ones - the picture is the clue)
        _old_carp_pond(s, rng)
        return
    if "照片" in note or "水位" in note:
        # (one shore photographed over the years beside the water-level sheets - the picture is the clue)
        _lake_records(s, rng)
        return
    s.gradient(0, 0.5, 226, 212)
    s.rect(0, 0.5, 1, 1, 165)
    for j in range(12):
        y = 0.54 + j * 0.04
        s.line([(0, y), (1, y + 0.004)], 182, 1)
    s.oval(0.36, 0.5, 0.5, 0.06, 150)
    for j in range(4):
        x = 0.22 + j * 0.08
        if era == "ancient" or era == "medieval":
            s.poly([(x - 0.025, 0.5), (x - 0.025, 0.42), (x, 0.38), (x + 0.025, 0.42), (x + 0.025, 0.5)], 140, 60, 1)
        else:
            s.rect(x - 0.025, 0.4, x + 0.025, 0.5, 140, 60, 1)
    for j in range(12):
        x = 0.02 + j * 0.015
        s.line([(x, 0.98), (x + 0.01, 0.72)], 90, 2)
    s.poly([(0.55, 0.82), (0.85, 0.82), (0.82, 0.87), (0.58, 0.87)], 100, 40, 2)
    for j in range(3):
        _fish(s, 0.62 + j * 0.07, 0.8, 0.03, 220, True)
    _fish(s, 0.4, 0.66, 0.035, 150)


def ty_night(s, era, rng):
    s.gradient(0, 0.7, 60, 35)
    for _ in range(40):
        s.disc(rng.random(), rng.random() * 0.4, 0.002, 200)
    _buildings(s, era, 0.85, rng, tone=30, tall=0.45, lit=230)
    s.rect(0, 0.85, 1, 1, 50)
    for j in range(5):
        x = 0.1 + j * 0.2
        s.line([(x, 0.95), (x, 0.7)], 25, 2)
        s.glow(x, 0.7, 0.08, 230)


def ty_space(s, era, rng, note=""):
    if "黑洞" in note:
        s.img.paste(20, (0, 0, s.w, s.h))
        for _ in range(80):
            s.disc(rng.random(), rng.random(), 0.002 + rng.random() * 0.003, 200)
        s.glow(0.5, 0.5, 0.4, 230)
        s.oval(0.5, 0.5, 0.22, 0.2, None, 250, 10)
        s.disc(0.5, 0.5, 0.15, 10)
        s.rect(0.04, 0.06, 0.96, 0.94, None, 120, 3)
        return
    (sc_moon if ("月" in note or era == "future") else sc_satellite)(s, rng)


def _typed_scene(name):
    return {"城市街景": ty_city, "建築落成": ty_build, "廢墟": ty_ruins, "農田收成": ty_farm, "市集人群": ty_market,
            "港口船隻": ty_harbor, "航海探險": ty_voyage, "戰後原野": ty_aftermath, "條約簽署": ty_treaty,
            "儀式祭典": ty_ceremony, "石碑祭壇": ty_altar, "礦坑": ty_mine, "實驗室": ty_lab, "工廠": ty_factory,
            "機器發明": ty_invention, "交通工具": ty_transport, "天象": ty_sky, "自然災害": ty_disaster,
            "醫院藥房": ty_clinic, "書與學者": ty_scholar, "地圖": ty_map, "龍的遠影": ty_dragon,
            "發光礦石": ty_glowstone, "時間異常": ty_anomaly,
            "動物": ty_animals, "河湖與魚": ty_lake, "夜景燈火": ty_night,
            "通訊": ty_comms,
            "太空": ty_space,
            "空無一人": lambda s, era, rng: sc_table(s, rng)}.get(name)


# (the picture kinds a batch may name - the prompt's list, docs/NEWS_PROMPT.md)
TYPED = ["城市街景", "建築落成", "廢墟", "農田收成", "市集人群", "港口船隻", "航海探險", "戰後原野", "條約簽署", "儀式祭典",
         "石碑祭壇", "礦坑", "實驗室", "工廠", "機器發明", "交通工具", "天象", "自然災害", "醫院藥房", "書與學者", "地圖",
         "龍的遠影", "發光礦石", "時間異常", "動物", "河湖與魚", "夜景燈火", "通訊", "太空", "空無一人"]


def typed(s, ed, rng):
    """An edition's picture by its kind, as its era would look, with what its description names added."""
    kind = ed.get("pic_type", "城市街景")
    era = era_of(float(ed["order"]))
    note = ed.get("pic", "")
    draw = _typed_scene(kind) or ty_city
    if kind in ("自然災害", "龍的遠影", "交通工具", "太空", "機器發明", "發光礦石", "地圖", "石碑祭壇", "時間異常", "實驗室",
                "港口船隻", "醫院藥房", "書與學者", "市集人群", "河湖與魚", "通訊"):
        draw(s, era, rng, note)
    else:
        draw(s, era, rng)
    if "龍" in note and kind not in ("龍的遠影", "石碑祭壇"):
        _dragon(s, 0.8, 0.14, 0.07, 50)
    if "發光" in note and ("石" in note or "礦" in note) and kind not in ("發光礦石", "石碑祭壇", "礦坑", "實驗室"):
        _glowstone(s, 0.9, 0.9, 0.2, rng)
    if "發光" in note and "魚" in note and kind != "河湖與魚":
        for j in range(3):
            _fish(s, 0.1 + j * 0.06, 0.93, 0.025, 225, True)
    if any(w in note for w in ("時鐘", "計時", "日晷")) and kind not in ("時間異常", "空無一人"):
        _clock(s, 0.1, 0.18, 0.08, int(rng.integers(1, 12)), int(rng.integers(0, 59)))
    if "旗" in note and kind not in ("儀式祭典", "條約簽署"):
        for j in range(3):
            _flag(s, 0.62 + j * 0.1, 0.5, 0.14, 230 if j % 2 else 120)
    if "探照燈" in note:
        for x in (0.2, 0.8):
            s.poly([(x, 0.72), (x - 0.12, 0.0), (x + 0.02, 0.0)], 235)

# ------------------------------------------------------------------ how each era prints its picture

def engraved(grey, cell):
    """A line engraving: darkness laid down as hatching, crossed where it's darker, outlines cut."""
    a = np.asarray(grey.filter(ImageFilter.GaussianBlur(cell * 0.3)), np.float32) / 255.0
    d = 1.0 - a
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    wob = np.sin(yy * 0.05) * cell * 0.15
    s1 = ((xx * 0.5 + yy * 0.866 + wob) / cell) % 1.0
    s2 = ((xx * 0.5 - yy * 0.866) / cell) % 1.0
    s3 = ((xx) / (cell * 0.8)) % 1.0
    ink = (np.abs(s1 - 0.5) * 2 < d * 0.95) | ((np.abs(s2 - 0.5) * 2 < (d - 0.45) * 1.4)) | ((np.abs(s3 - 0.5) * 2 < (d - 0.75) * 2.0))
    edges = np.asarray(grey.filter(ImageFilter.GaussianBlur(1.2)).filter(ImageFilter.FIND_EDGES), np.float32) > 22
    out = np.where(ink | edges, 0, 255).astype(np.uint8)
    return Image.fromarray(out).filter(ImageFilter.GaussianBlur(0.5))


def halftone(grey, cell):
    """A halftone photograph: darkness as dots on a screen turned 45 degrees; a little soft, as photographs were."""
    g = grey.filter(ImageFilter.GaussianBlur(cell * 0.5))
    a = np.asarray(g, np.float32) / 255.0
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    u = (xx + yy) / (cell * 1.4142)
    v = (xx - yy) / (cell * 1.4142)
    du = (u % 1.0) - 0.5
    dv = (v % 1.0) - 0.5
    r = np.sqrt(np.clip(1.0 - a, 0, 1)) * 0.72
    ink = np.hypot(du, dv) < r
    return Image.fromarray(np.where(ink, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6))


def sketched(grey, rng):
    """A pencil sketch: its outlines drawn twice, a little off, and loose shading where it's dark."""
    edges = grey.filter(ImageFilter.GaussianBlur(1.0)).filter(ImageFilter.FIND_EDGES)
    e = np.asarray(edges, np.float32)
    h, w = e.shape
    out = np.ones((h, w), np.float32) * 255.0
    for dx, dy, k in ((0, 0, 1.0), (2, 1, 0.6), (-1, 2, 0.4)):
        sh = np.roll(np.roll(e, dy, 0), dx, 1)
        out -= np.clip(sh * 4.0, 0, 200) * k
    a = np.asarray(grey, np.float32) / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    jit = noise(w, h, rng, 20, 2) * 6.0
    stroke = (((xx + yy + jit) / 9.0) % 1.0) < (1.0 - a) * 0.75
    out -= stroke * 110.0 * (1.0 - a)
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.4))


def pictured(ed):
    """Whether an edition has a picture at all.

    User request ("報紙、石板、圖版等等，不需要每張都有圖示，可以挑選幾個重大事件有放圖即可，多數使用文字敘述，要不然
    美術工作量大、而且光用程式寫出來的圖示也不夠精美"): only the turning points drawn by hand (scene) and the few
    written ones picked for a picture (pic_type - the event's own, or one whose picture is itself the clue)
    have one; every other page is words only, set larger to fill the room the picture took."""
    return bool(ed.get("scene") or ed.get("pic_type"))


def picture(ed, w, h, rng, style=None):
    """An edition's picture (L, 0 = ink): its own scene if it has one, else its kind's; printed as its age
    and what it's on would (style: carved in clay or stone, brushed on bamboo, woodcut on skin or papyrus,
    a pencil sketch; or, on a newspaper, a line engraving before 1900 and a halftone after)."""
    s = Scene(w, h, 225)
    if ed.get("scene"):
        SCENES[ed["scene"]](s, rng)
    else:
        typed(s, ed, rng)
    if style == "carved":
        return carved(s.img), style
    if style == "brush":
        return brushed(s.img), style
    if style == "woodcut":
        return engraved(s.img, max(6, h / 50)), style
    if style == "sketch" or ed.get("hand"):
        return sketched(s.img, rng), "sketch"
    if ed["order"] < ENGRAVED_UNTIL:
        return engraved(s.img, max(5, h / 70)), "engraved"
    return halftone(s.img, max(5, h / (60 if ed.get("rough") else 90))), "halftone"


# ------------------------------------------------------------------ the page

def paper(w, h, rng, age, rough):
    """Newsprint: whiter when new, yellowing with age (0..1), foxed and stained, its edges browned."""
    new = np.array((0.93, 0.92, 0.88))
    old = np.array((0.82, 0.71, 0.52))
    base = new + (old - new) * age
    a = np.ones((h, w, 3), np.float32) * base
    fib = noise(w, h, rng, 60, 2)
    a *= (0.96 + fib * 0.06)[..., None]
    broad = noise(w, h, rng, 3, 3)
    a *= (0.93 + broad * 0.1)[..., None]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    rim = np.minimum(np.minimum(xx, w - 1 - xx) / w, np.minimum(yy, h - 1 - yy) / h)
    burn = np.clip(1.0 - rim / (0.03 + 0.05 * age), 0, 1) ** 1.5 * (0.25 + 0.35 * age + (0.25 if rough else 0))
    a *= (1.0 - burn[..., None] * np.array((0.35, 0.5, 0.75)))
    for _ in range(int(6 + 40 * age)):
        x, y = rng.random() * w, rng.random() * h
        r = (2 + rng.random() * 9) * w / 1024
        k = np.clip(1.0 - np.hypot(xx - x, yy - y) / r, 0, 1)
        a *= (1.0 - k[..., None] * 0.25 * np.array((0.5, 0.7, 1.0)))
    for _ in range(int(1 + 4 * age + (4 if rough else 0))):
        x, y = rng.random() * w, rng.random() * h
        r = (40 + rng.random() * 140) * w / 1024
        d = np.hypot(xx - x, yy - y)
        ring = np.clip(1.0 - np.abs(d - r) / (6 * w / 1024), 0, 1) * 0.12 + np.clip(1.0 - d / r, 0, 1) * 0.05
        a *= (1.0 - ring[..., None] * np.array((0.4, 0.6, 1.0)))
    # (the crease across the middle where it's folded)
    crease = np.exp(-((yy - h * 0.5) / (h * 0.004)) ** 2) * 0.12 + np.exp(-((yy - h * 0.5) / (h * 0.03)) ** 2) * 0.04
    a *= (1.0 - crease[..., None])
    if rough:
        a *= (1.0 - np.exp(-((xx - w * 0.5) / (w * 0.004)) ** 2) * 0.1)[..., None]
    return Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))


def greek(d, x0, y0, x1, y1, rng, ink, line_h):
    """Lines of small type, too small to read: bars of word lengths, now and then a short last line."""
    y = y0
    while y + line_h * 0.6 < y1:
        x = x0
        end = x1 if rng.random() > 0.12 else x0 + (x1 - x0) * (0.3 + rng.random() * 0.5)
        while x < end:
            wd = line_h * (0.6 + rng.random() * 2.6)
            d.rectangle([x, y + line_h * 0.3, min(end, x + wd), y + line_h * 0.58], fill=ink + (int(90 + rng.random() * 50),))
            x += wd + line_h * 0.22
        y += line_h


def flow(d, paras, cols, f, ink, lead):
    """The story's paragraphs poured into `cols` (rectangles) in turn; where each column's text ends."""
    lines = []
    for p in paras:
        lines += wrap("　　" + p, f, min(c[2] - c[0] for c in cols))
    ends = []
    i = 0
    for (x0, y0, x1, y1) in cols:
        y = y0
        while i < len(lines) and y + f.size <= y1:
            d.text((x0, y), lines[i], font=f, fill=ink)
            y += f.size * lead
            i += 1
        ends.append(y)
    return ends


def masthead(img, d, ed, W, H, ink, rng, colour):
    era = ed["order"]
    top, bot = H * 0.025, H * 0.115
    name = ed["paper"]
    weight = 800 if ed.get("story") else 900
    f = fit(name, lambda px: serif(px, weight), W * 0.56, H * 0.075)
    if colour:
        d.rectangle([W * 0.04, top, W * 0.96, bot], fill=colour)
        d.text(((W - f.getlength(name)) / 2, top + (bot - top - f.size) / 2 - f.size * 0.08), name, font=f, fill=(250, 246, 236))
    else:
        d.text(((W - f.getlength(name)) / 2, top + (bot - top - f.size) / 2 - f.size * 0.08), name, font=f, fill=ink)
        if era < 1800:
            for sx in (W * 0.1, W * 0.9):
                r = H * 0.03
                cy = (top + bot) / 2
                d.ellipse([sx - r, cy - r, sx + r, cy + r], outline=ink, width=max(2, int(W * 0.002)))
                for k in range(8):
                    a = k * math.pi / 4
                    d.line([(sx + math.cos(a) * r * 0.4, cy + math.sin(a) * r * 0.4), (sx + math.cos(a) * r * 0.85, cy + math.sin(a) * r * 0.85)], fill=ink, width=max(2, int(W * 0.002)))
    fs = serif(H * 0.016, 500)
    for side, text in ((0, ed["date"]), (1, ed["issue"])):
        if not colour and era >= 1800:
            bx0 = W * 0.05 if side == 0 else W * 0.8
            d.rectangle([bx0, top + H * 0.012, bx0 + W * 0.15, bot - H * 0.012], outline=ink, width=max(2, int(W * 0.0015)))
            fbox = fit(text, lambda px: serif(px, 500), W * 0.14, H * 0.016, H * 0.009)
            d.text((bx0 + (W * 0.15 - fbox.getlength(text)) / 2, (top + bot - fbox.size) / 2), text, font=fbox, fill=ink)
    y = bot + H * 0.008
    d.line([(W * 0.04, y), (W * 0.96, y)], fill=ink, width=max(3, int(H * 0.0028)))
    d.line([(W * 0.04, y + H * 0.005), (W * 0.96, y + H * 0.005)], fill=ink, width=max(1, int(H * 0.001)))
    line = "　".join(t for t in (ed["date"], ed["issue"], "本報訊") if t)
    d.text((W * 0.05, y + H * 0.009), line, font=fs, fill=ink)
    tag = "每份一文" if era < 1900 else ("免費取閱" if ed.get("story") else "每份五角")
    d.text((W * 0.95 - fs.getlength(tag), y + H * 0.009), tag, font=fs, fill=ink)
    y2 = y + H * 0.03
    d.line([(W * 0.04, y2), (W * 0.96, y2)], fill=ink, width=max(1, int(H * 0.0012)))
    return y2


def words_only(d, ed, W, H, y, ink, rng):
    """A front page with no picture (see pictured): the story set large in two columns under the headline,
    then the day's other news in the columns below it - their headlines legible, their type too small to
    read - and the notices on the right; where that lower part starts."""
    lead = 1.6
    x0, x1, gap = W * 0.04, W * 0.96, W * 0.03
    cw = (x1 - x0 - gap) / 2
    fl = largest(lambda px: serif(px, 400),
                 lambda f: math.ceil(para_h(ed["body"], f, cw, 1) / f.size / 2) * f.size * lead <= H * 0.56 - y,
                 H * 0.028, H * 0.02)
    lines = []
    for p in ed["body"]:
        lines += wrap("　　" + p, fl, cw)
    y1 = y + math.ceil(len(lines) / 2) * fl.size * lead
    flow(d, ed["body"], [(x0, y, x0 + cw, y1), (x0 + cw + gap, y, x1, y1)], fl, ink, lead)
    thin = max(1, int(W * 0.001))
    d.line([(x0 + cw + gap / 2, y), (x0 + cw + gap / 2, y1)], fill=ink + (160,), width=thin)
    y1 += H * 0.004
    d.line([(x0, y1), (x1, y1)], fill=ink, width=max(2, int(H * 0.0015)))
    d.line([(x0, y1 + H * 0.004), (x1, y1 + H * 0.004)], fill=ink, width=thin)
    top = y1 + H * 0.016
    small = H * 0.0175 * 0.8
    more = list(ed.get("more", []))
    for cx0, cx1 in ((W * 0.04, W * 0.33), (W * 0.355, W * 0.645)):
        yy = top
        if more:
            text = more.pop(0)
            fm = fit(text, lambda px: serif(px, 800), cx1 - cx0, H * 0.026, H * 0.019)
            for ln in wrap(text, fm, cx1 - cx0):
                d.text((cx0, yy), ln, font=fm, fill=ink)
                yy += fm.size * 1.25
            yy += small * 0.6
        greek(d, cx0, yy, cx1, H * 0.97, rng, ink, small * 1.3)
    for x in (W * 0.343, W * 0.655):
        d.line([(x, top), (x, H * 0.97)], fill=ink + (160,), width=thin)
    return top


def page(ed):
    # (each edition its own dice, the same every run)
    rng = np.random.default_rng(sum(ord(c) * 131 ** i for i, c in enumerate(ed["id"])) % (2 ** 31))
    W, H = PAGE[0] * SS, PAGE[1] * SS
    medium = ed.get("medium", "報紙")
    if medium in MEDIA:
        return MEDIA[medium](ed, rng, W, H).resize(PAGE, Image.LANCZOS)
    age = float(ed["age"]) if "age" in ed else era_age(float(ed["order"]))
    hand = bool(ed.get("hand")) or medium == "手抄"
    rough = bool(ed.get("rough")) or medium in ("傳單", "手抄")
    img = paper(W, H, rng, age, rough)
    d = ImageDraw.Draw(img, "RGBA")
    fade = min(1.0, age * 0.8)
    ink = tuple(int(v) for v in (np.array((22, 22, 26)) * (1 - fade) + np.array((58, 42, 28)) * fade))
    if hand:
        return hand_page(img, d, ed, W, H, rng)
    colour = (150, 32, 28) if ed["order"] >= 1990 and not rough else None
    if rough:
        y = handbill_head(d, ed, W, H, ink)
    else:
        y = masthead(img, d, ed, W, H, ink, rng, colour)
    # (the headline, in one line or two; the subheading under it, between rules)
    hl = ed["headline"]
    f = fit(hl, lambda px: serif(px, 900), W * 0.9, H * 0.07, H * 0.045)
    if f.getlength(hl) > W * 0.9:
        f = serif(H * 0.045, 900)
    lines = wrap(hl, f, W * 0.9)
    y += H * 0.012
    for ln in lines:
        d.text(((W - f.getlength(ln)) / 2, y), ln, font=f, fill=ink)
        y += f.size * 1.12
    fsub = fit(ed["sub"], lambda px: serif(px, 600), W * 0.86, H * 0.026)
    y += H * 0.004
    d.text(((W - fsub.getlength(ed["sub"])) / 2, y), ed["sub"], font=fsub, fill=ink)
    y += fsub.size * 1.5
    d.line([(W * 0.04, y), (W * 0.96, y)], fill=ink, width=max(2, int(H * 0.0015)))
    y += H * 0.012
    if pictured(ed):
        # (the picture on the left of the upper half, its caption under it; the story beside it and on below)
        px0, px1 = W * 0.04, W * 0.63
        py0, py1 = y, H * 0.47
        pic, style = picture(ed, int(px1 - px0), int(py1 - py0), rng)
        inked = Image.new("RGB", pic.size, ink)
        mask = ImageChops.invert(pic)
        img.paste(inked, (int(px0), int(py0)), mask)
        d = ImageDraw.Draw(img, "RGBA")
        d.rectangle([px0, py0, px1, py1], outline=ink, width=max(2, int(H * 0.0012)))
        fcap = serif(H * 0.0135, 400)
        cap = ("本報繪圖：" if style == "engraved" else "本報攝影：") + ed["headline"]
        d.text((px0, py1 + H * 0.005), cap, font=fcap, fill=ink)
        fb = serif(H * 0.0175, 400)
        lead = 1.55
        cols = [(W * 0.66, py0, W * 0.96, H * 0.49),
                (W * 0.04, H * 0.515, W * 0.33, H * 0.97),
                (W * 0.355, H * 0.515, W * 0.645, H * 0.97)]
        d.line([(W * 0.648, py0), (W * 0.648, H * 0.49)], fill=ink + (160,), width=max(1, int(W * 0.001)))
        d.line([(W * 0.343, H * 0.515), (W * 0.343, H * 0.97)], fill=ink + (160,), width=max(1, int(W * 0.001)))
        d.line([(W * 0.655, H * 0.515), (W * 0.655, H * 0.97)], fill=ink + (160,), width=max(1, int(W * 0.001)))
        ends = flow(d, ed["body"], cols, fb, ink, lead)
        small = fb.size * 0.8
        more = list(ed.get("more", []))
        fm = serif(H * 0.024, 800)
        for i, ((x0, y0, x1, y1), e) in enumerate(zip(cols, ends)):
            y = e + (small * 1.5 if e > y0 else 0)
            # (below the story, the day's other news: its headline legible, its type too small to read)
            if i > 0 and more and y + fm.size * 4 < y1:
                text = more.pop(0)
                fm = fit(text, lambda px: serif(px, 800), x1 - x0, H * 0.024, H * 0.019)
                for ln in wrap(text, fm, x1 - x0):
                    d.text((x0, y), ln, font=fm, fill=ink)
                    y += fm.size * 1.25
                y += small * 0.6
            if y + small * 3 < y1:
                greek(d, x0, y, x1, y1, rng, ink, small * 1.3)
        top = H * 0.515
    else:
        top = words_only(d, ed, W, H, y, ink, rng)
    side_column(d, ed, W * 0.67, top, W * 0.96, H * 0.97, ink, rng)
    out = img.resize(PAGE, Image.LANCZOS)
    if ed["order"] < 1800:
        out = out.filter(ImageFilter.GaussianBlur(0.35))
    return out

# ------------------------------------------------------------------ the records before newspapers
# User request ("依照人類有文明紀錄開始依照年份 ... 讓玩家慢慢透過取得報紙去拼出人類最後消失的原因"): before 1605
# there were no newspapers, so the oldest records are what their age wrote on - each edition's "medium":
# a clay tablet, a stele, bamboo slips, papyrus, parchment, a court gazette, a handwritten newsletter - each
# a page of its own look, the same size as a newspaper's (the game shows them all alike).

def carved(grey):
    """Cut into clay or stone: the scene's outlines incised, its dark parts pecked - 0 where cut."""
    g = grey.filter(ImageFilter.GaussianBlur(1.5))
    e = np.asarray(g.filter(ImageFilter.FIND_EDGES), np.float32)
    a = np.asarray(g, np.float32) / 255.0
    pecks = (a < 0.55) & (np.random.default_rng(3).random(a.shape) < 0.3)
    out = np.where((e > 14) | pecks, 0, 255).astype(np.uint8)
    return Image.fromarray(out).filter(ImageFilter.MinFilter(3))


def brushed(grey):
    """Painted in ink: three washes and a brushed outline."""
    g = grey.filter(ImageFilter.GaussianBlur(3))
    a = np.asarray(g, np.float32) / 255.0
    tone = np.where(a < 0.35, 0.18, np.where(a < 0.7, 0.62, 1.0)) * 255.0
    e = np.asarray(grey.filter(ImageFilter.GaussianBlur(1.2)).filter(ImageFilter.FIND_EDGES), np.float32) > 18
    tone[e] = 25.0
    return Image.fromarray(tone.astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.0))


def surface(w, h, rng, base, grain=0.1, mottle=0.18):
    a = np.ones((h, w, 3), np.float32) * np.array(base, np.float32)
    fine = noise(w, h, rng, 90, 2)
    broad = noise(w, h, rng, 4, 3)
    a *= (1.0 + (fine[..., None] - 0.5) * grain * 2.0) * (1.0 + (broad[..., None] - 0.5) * mottle * 2.0)
    return a


def to_img(a):
    return Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))


def carve_in(img, mask, dark, light):
    """`mask` (L, 255 where cut) cut into `img`: the groove darker, its lower lip catching the light."""
    m = mask.filter(ImageFilter.GaussianBlur(0.8))
    lip = ImageChops.subtract(ImageChops.offset(m, 3, 3), m)
    img.paste(Image.new("RGB", img.size, light), (0, 0), lip.point(lambda v: int(v * 0.55)))
    shade = ImageChops.subtract(m, ImageChops.offset(m, 2, 2))
    img.paste(Image.new("RGB", img.size, dark), (0, 0), m.point(lambda v: int(v * 0.95)))
    img.paste(Image.new("RGB", img.size, tuple(int(c * 0.6) for c in dark)), (0, 0), shade)
    return img


def rounded(img, radius, rng, back=(34, 28, 22), ragged=0.0):
    """`img` with rounded (or ragged) edges over a dark ground."""
    w, h = img.size
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=255)
    if ragged:
        a = np.asarray(m, np.float32) / 255.0
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
        rim = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy))
        tear = noise(w, h, rng, 40, 3) * ragged * w * 0.03
        a = a * (rim > tear)
        m = Image.fromarray((a * 255).astype(np.uint8))
    out = Image.new("RGB", (w, h), back)
    out.paste(img, (0, 0), m.filter(ImageFilter.GaussianBlur(1.5)))
    return out


def rimmed(a, depth, light_tl=1.12, dark_br=0.7):
    """Rounded at its edges: lighter toward the top left, darker toward the bottom right."""
    h, w = a.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = np.clip(np.minimum(xx, yy) / depth, 0, 1)
    b = np.clip(np.minimum(w - 1 - xx, h - 1 - yy) / depth, 0, 1)
    a = a * (light_tl + (1.0 - light_tl) * t)[..., None]
    return a * (dark_br + (1.0 - dark_br) * b)[..., None]


def cracks(d, w, h, rng, fill, n=4):
    for _ in range(n):
        x, y = rng.random() * w, rng.random() * h
        pts = [(x, y)]
        for _ in range(int(4 + rng.random() * 6)):
            x += (rng.random() - 0.5) * w * 0.08
            y += (rng.random() - 0.2) * h * 0.05
            pts.append((x, y))
        d.line(pts, fill=fill, width=max(2, int(w * 0.002)))


def hblock(d, text, f, x0, y0, width, fill, lead=1.55, indent=True):
    y = y0
    for ln in wrap(("　　" if indent else "") + text, f, width):
        d.text((x0, y), ln, font=f, fill=fill)
        y += f.size * lead
    return y


def centred(d, text, f, cx, y, fill):
    d.text((cx - f.getlength(text) / 2, y), text, font=f, fill=fill)
    return y + f.size


def place(img, pic, x, y, colour):
    """A picture (L, 0 = ink) inked onto `img` at (x, y)."""
    img.paste(Image.new("RGB", pic.size, colour), (int(x), int(y)), ImageChops.invert(pic))


def clay_page(ed, rng, W, H):
    base = (0.62, 0.47, 0.33)
    a = rimmed(surface(W, H, rng, base, 0.14, 0.2), W * 0.05)
    img = to_img(a)
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    y = centred(md, ed["paper"] + "　" + ed["date"], serif(H * 0.022, 700), W / 2, H * 0.035, 255) + H * 0.01
    md.line([(W * 0.07, y), (W * 0.93, y)], fill=255, width=6)
    md.line([(W * 0.07, y + 12), (W * 0.93, y + 12)], fill=255, width=3)
    fh = fit(ed["headline"], lambda px: serif(px, 900), W * 0.84, H * 0.075)
    y = centred(md, ed["headline"], fh, W / 2, y + H * 0.02, 255) + H * 0.012
    fs = fit(ed["sub"], lambda px: serif(px, 600), W * 0.84, H * 0.03)
    y = centred(md, ed["sub"], fs, W / 2, y, 255) + H * 0.02
    if pictured(ed):
        pw, ph = int(W * 0.84), int(H * 0.28)
        pic, _ = picture(ed, pw, ph, rng, "carved")
        mask.paste(Image.new("L", pic.size, 255), (int(W * 0.08), int(y)), ImageChops.invert(pic))
        md.rectangle([W * 0.08, y, W * 0.08 + pw, y + ph], outline=255, width=6)
        y += ph + H * 0.03
        fb = serif(H * 0.024, 600)
    else:
        y += H * 0.02
        room = H * 0.9 - y - len(ed.get("more", [])) * H * 0.032
        fb = largest(lambda px: serif(px, 600), lambda f: para_h(ed["body"], f, W * 0.82, 1.5, indent="") <= room,
                     H * 0.04, H * 0.024)
    for p in ed["body"]:
        for ln in wrap(p, fb, W * 0.82):
            md.text((W * 0.09, y), ln, font=fb, fill=255)
            y += fb.size * 1.5
            md.line([(W * 0.07, y - fb.size * 0.2), (W * 0.93, y - fb.size * 0.2)], fill=255, width=3)
    fm = serif(H * 0.02, 700)
    for t in ed.get("more", []):
        md.text((W * 0.09, y + H * 0.008), "旁記：" + t, font=fm, fill=255)
        y += fm.size * 1.6
    for k in range(int(H * 0.9 / (H * 0.03))):
        yy = H * 0.05 + k * H * 0.03
        md.polygon([(W * 0.025, yy), (W * 0.045, yy + H * 0.008), (W * 0.025, yy + H * 0.016)], fill=255)
    img = carve_in(img, mask, tuple(int(c * 255 * 0.5) for c in base), tuple(min(255, int(c * 255 * 1.25)) for c in base))
    cracks(ImageDraw.Draw(img), W, H, rng, (70, 52, 38), 5)
    return rounded(img, int(W * 0.06), rng)


def stele_page(ed, rng, W, H):
    base = (0.56, 0.55, 0.52)
    a = surface(W, H, rng, base, 0.2, 0.16)
    speck = np.random.default_rng(9).random((H, W)) < 0.02
    a[speck] *= 0.7
    lich = np.clip((noise(W, H, rng, 6, 3) - 0.68) * 4, 0, 1)
    a = a * (1 - lich[..., None] * 0.35) + lich[..., None] * np.array((0.45, 0.5, 0.36)) * 0.35
    img = to_img(rimmed(a, W * 0.04))
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    md.rectangle([W * 0.05, H * 0.14, W * 0.95, H * 0.96], outline=255, width=8)
    md.arc([W * 0.05, H * 0.02, W * 0.95, H * 0.3], 180, 360, fill=255, width=8)
    if pictured(ed):
        pw, ph = int(W * 0.7), int(H * 0.22)
        pic, _ = picture(ed, pw, ph, rng, "carved")
        mask.paste(Image.new("L", pic.size, 255), (int(W * 0.15), int(H * 0.08)), ImageChops.invert(pic))
        y = H * 0.33
    else:
        # (no picture: the arch carries the stele's title, as a stele's head does, and the words start higher)
        ft = fit(ed["paper"], lambda px: serif(px, 900), W * 0.5, H * 0.05)
        centred(md, ed["paper"], ft, W / 2, H * 0.075, 255)
        md.line([(W * 0.3, H * 0.075 + ft.size * 1.35), (W * 0.7, H * 0.075 + ft.size * 1.35)], fill=255, width=5)
        y = H * 0.18
    fh = fit(ed["headline"], lambda px: serif(px, 900), W * 0.8, H * 0.07)
    y = centred(md, ed["headline"], fh, W / 2, y, 255) + H * 0.012
    fs = fit(ed["sub"], lambda px: serif(px, 700), W * 0.8, H * 0.03)
    y = centred(md, ed["sub"], fs, W / 2, y, 255) + H * 0.03
    fb = serif(H * 0.025, 700) if pictured(ed) else largest(
        lambda px: serif(px, 700), lambda f: para_h(ed["body"], f, W * 0.8, 1.55, H * 0.01) <= H * 0.84 - y,
        H * 0.04, H * 0.025)
    for p in ed["body"]:
        y = hblock(md, p, fb, W * 0.1, y, W * 0.8, 255, 1.55) + H * 0.01
    fm = serif(H * 0.02, 700)
    y = max(y + H * 0.01, H * 0.86)
    centred(md, (ed["paper"] + "　" if pictured(ed) else "") + ed["date"], fm, W / 2, y, 255)
    if ed.get("more"):
        centred(md, "・".join(ed["more"]), fm, W / 2, y + fm.size * 1.6, 255)
    img = carve_in(img, mask, (52, 50, 47), (212, 209, 199))
    cracks(ImageDraw.Draw(img), W, H, rng, (60, 58, 54), 3)
    # (its top arched, the rest square)
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).rectangle([0, H * 0.15, W, H], fill=255)
    ImageDraw.Draw(m).ellipse([0, 0, W, H * 0.32], fill=255)
    out = Image.new("RGB", (W, H), (30, 28, 26))
    out.paste(img, (0, 0), m.filter(ImageFilter.GaussianBlur(2)))
    return out


def vcolumns(d, text, f, x_right, col_w, y0, y1, fill, cols):
    """`text` down columns right to left from x_right, each col_w wide; how many columns it took."""
    step = f.size * 1.06
    per = max(1, int((y1 - y0) // step))
    used = 0
    for start in range(0, len(text), per):
        cx = x_right - col_w * (used + 0.5)
        for i, ch in enumerate(text[start:start + per]):
            d.text((cx - f.getlength(ch) / 2, y0 + i * step), ch, font=f, fill=fill)
        used += 1
        if used >= cols:
            break
    return used


def bamboo_page(ed, rng, W, H):
    img = Image.new("RGB", (W, H), (36, 28, 22))
    d = ImageDraw.Draw(img, "RGBA")
    n = 16
    sw = W / n
    for i in range(n):
        x0 = i * sw + 3
        off = (rng.random() - 0.5) * H * 0.02
        a = surface(int(sw - 6), int(H * 0.94), rng, (0.78, 0.64, 0.4), 0.12, 0.12)
        a *= (0.9 + 0.1 * np.sin(np.linspace(0, math.pi, a.shape[1])))[None, :, None]
        for node in (0.3, 0.68):
            r = int(a.shape[0] * node)
            a[r:r + 6] *= 0.75
        img.paste(to_img(a), (int(x0), int(H * 0.03 + off)))
    ink = (34, 24, 16)
    # (the picture painted across the leftmost slips; the words down the others, right to left)
    pcols = 5 if pictured(ed) else 0
    if pcols:
        pic, _ = picture(ed, int(sw * pcols - 12), int(H * 0.5), rng, "brush")
        img.paste(Image.new("RGB", pic.size, ink), (6, int(H * 0.2)), ImageChops.invert(pic).point(lambda v: int(v * 0.85)))
    d = ImageDraw.Draw(img, "RGBA")
    y0, y1 = H * 0.06, H * 0.95
    x = W
    used = vcolumns(d, ed["headline"], kai(sw * 0.72, True), x, sw, y0, y1, ink, 2)
    x -= sw * used
    used = vcolumns(d, ed["paper"] + "　" + ed["date"], kai(sw * 0.5), x, sw, y0, y1, ink, 1)
    x -= sw * used
    used = vcolumns(d, ed["sub"], kai(sw * 0.58), x, sw, y0, y1, ink, 2)
    x -= sw * used
    left = int(round(x / sw)) - pcols
    body = "".join(ed["body"])
    fb = kai(sw * (0.6 if pcols else 0.66))
    while fb.size > 20:
        per = int((y1 - y0) // (fb.size * 1.06))
        need = math.ceil(len(body) / per) + math.ceil(len("　".join(ed.get("more", []))) / per)
        if need <= left:
            break
        fb = kai(fb.size - 4)
    used = vcolumns(d, body, fb, x, sw, y0, y1, ink, left)
    x -= sw * used
    if ed.get("more") and x > sw * (pcols + 0.5):
        vcolumns(d, "　".join(ed["more"]), kai(fb.size * 0.85), x, sw, y0, y1, ink + (200,), int(round(x / sw)) - pcols)
    for cy in (0.16, 0.86):
        d.line([(0, H * cy), (W, H * cy)], fill=(70, 46, 28), width=10)
        for i in range(n):
            d.line([(i * sw + 3, H * cy - 8), (i * sw + 3, H * cy + 8)], fill=(50, 32, 20), width=6)
    return img


def papyrus_page(ed, rng, W, H):
    a = surface(W, H, rng, (0.84, 0.74, 0.52), 0.08, 0.12)
    for i in range(0, W, 26):
        a[:, i:i + 13] *= 0.96 + 0.04 * rng.random()
    for j in range(0, H, 30):
        a[j:j + 15] *= 0.97 + 0.03 * rng.random()
    img = to_img(rimmed(a, W * 0.04, 1.0, 0.8))
    d = ImageDraw.Draw(img, "RGBA")
    red, black = (150, 40, 26), (34, 26, 20)
    y = centred(d, ed["paper"] + "　" + ed["date"], kai(H * 0.022), W / 2, H * 0.04, black) + H * 0.015
    fh = fit(ed["headline"], lambda px: kai(px, True), W * 0.84, H * 0.07)
    y = centred(d, ed["headline"], fh, W / 2, y, red) + H * 0.01
    y = centred(d, ed["sub"], fit(ed["sub"], kai, W * 0.84, H * 0.03), W / 2, y, red) + H * 0.025
    if pictured(ed):
        pw, ph = int(W * 0.84), int(H * 0.3)
        pic, _ = picture(ed, pw, ph, rng, "woodcut")
        place(img, pic, W * 0.08, y, black)
        d = ImageDraw.Draw(img, "RGBA")
        y += ph + H * 0.03
    room = H * 0.9 - y - len(ed.get("more", [])) * H * 0.027
    fb = kai(H * 0.026) if pictured(ed) else largest(
        kai, lambda f: para_h(ed["body"], f, W * 0.82, 1.55, H * 0.008) <= room, H * 0.042, H * 0.026)
    for p in ed["body"]:
        y = hblock(d, p, fb, W * 0.09, y, W * 0.82, black) + H * 0.008
    for t in ed.get("more", []):
        y = centred(d, "◆ " + t, kai(H * 0.021), W / 2, y + H * 0.006, red)
    return rounded(img, 8, rng, ragged=1.0)


def parchment_page(ed, rng, W, H):
    a = surface(W, H, rng, (0.88, 0.79, 0.6), 0.06, 0.2)
    vein = np.clip((noise(W, H, rng, 12, 2) - 0.6) * 3, 0, 1)
    a *= (1 - vein[..., None] * 0.08)
    img = to_img(rimmed(a, W * 0.08, 1.0, 0.72))
    d = ImageDraw.Draw(img, "RGBA")
    brown, red, gold = (66, 40, 22), (140, 36, 24), (178, 132, 50)
    for inset, wd in ((0.04, 6), (0.055, 2)):
        d.rectangle([W * inset, H * inset * 0.76, W * (1 - inset), H * (1 - inset * 0.76)], outline=red, width=wd)
    y = centred(d, ed["paper"] + "　" + ed["date"], kai(H * 0.021), W / 2, H * 0.06, brown) + H * 0.015
    hl = ed["headline"]
    fh = fit(hl[1:], lambda px: kai(px, True), W * 0.62, H * 0.065)
    box = fh.size * 1.6
    x0 = (W - box - W * 0.02 - fh.getlength(hl[1:])) / 2
    d.rectangle([x0, y, x0 + box, y + box], fill=red, outline=gold, width=5)
    fi = kai(box * 0.75, True)
    d.text((x0 + (box - fi.getlength(hl[0])) / 2, y + box * 0.08), hl[0], font=fi, fill=gold)
    d.text((x0 + box + W * 0.02, y + (box - fh.size) / 2), hl[1:], font=fh, fill=brown)
    y += box + H * 0.012
    y = centred(d, ed["sub"], fit(ed["sub"], kai, W * 0.8, H * 0.028), W / 2, y, red) + H * 0.02
    if pictured(ed):
        pw, ph = int(W * 0.8), int(H * 0.27)
        pic, _ = picture(ed, pw, ph, rng, "woodcut")
        place(img, pic, W * 0.1, y, brown)
        d = ImageDraw.Draw(img, "RGBA")
        y += ph + H * 0.025
    room = H * 0.84 - y - len(ed.get("more", [])) * H * 0.025
    fb = kai(H * 0.025) if pictured(ed) else largest(
        kai, lambda f: para_h(ed["body"], f, W * 0.8, 1.55, H * 0.008) <= room, H * 0.04, H * 0.025)
    for p in ed["body"]:
        y = hblock(d, p, fb, W * 0.1, y, W * 0.8, brown) + H * 0.008
    for t in ed.get("more", []):
        y = centred(d, "＊ " + t, kai(H * 0.02), W / 2, y + H * 0.005, red)
    cx, cy, r = W * 0.8, H * 0.9, W * 0.06
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(150, 30, 26, 230))
    d.ellipse([cx - r * 0.7, cy - r * 0.7, cx + r * 0.7, cy + r * 0.7], outline=(110, 20, 18), width=4)
    return rounded(img, 10, rng, ragged=0.6)


def gazette_page(ed, rng, W, H):
    img = to_img(rimmed(surface(W, H, rng, (0.9, 0.84, 0.7), 0.06, 0.12), W * 0.03, 1.0, 0.85))
    d = ImageDraw.Draw(img, "RGBA")
    red, ink = (168, 52, 40), (30, 24, 18)
    n = 14
    cw = W * 0.9 / n
    d.rectangle([W * 0.05, H * 0.05, W * 0.95, H * 0.95], outline=red, width=6)
    for i in range(1, n):
        d.line([(W * 0.05 + i * cw, H * 0.05), (W * 0.05 + i * cw, H * 0.95)], fill=red + (150,), width=2)
    x = W * 0.95
    y0, y1 = H * 0.07, H * 0.93
    used = vcolumns(d, ed["paper"], kai(cw * 0.8, True), x, cw, y0, y1, red, 1)
    x -= cw * used
    used = vcolumns(d, ed["date"], kai(cw * 0.5), x, cw, y0, y1, ink, 1)
    x -= cw * used
    used = vcolumns(d, ed["headline"], kai(cw * 0.75, True), x, cw, y0, y1, ink, 2)
    x -= cw * used
    used = vcolumns(d, ed["sub"], kai(cw * 0.55), x, cw, y0, y1, ink, 1)
    x -= cw * used
    pic_cols = 4 if pictured(ed) else 0
    left = int(round((x - W * 0.05) / cw)) - pic_cols
    used = vcolumns(d, "".join(ed["body"]), kai(cw * (0.55 if pic_cols else 0.62)), x, cw, y0, y1, ink, left)
    x -= cw * used
    if ed.get("more") and x - W * 0.05 > cw * (pic_cols + 0.5):
        vcolumns(d, "　".join(ed["more"]), kai(cw * 0.48), x, cw, y0, y1, ink, int(round((x - W * 0.05) / cw)) - pic_cols)
    if pic_cols:
        pw, ph = int(cw * pic_cols - 16), int(H * 0.36)
        pic, _ = picture(ed, pw, ph, rng, "woodcut")
        place(img, pic, W * 0.05 + 8, H * 0.55, ink)
    return img


def letter_page(ed, rng, W, H):
    a = surface(W, H, rng, (0.9, 0.86, 0.75), 0.05, 0.12)
    for j in range(0, H, 14):
        a[j:j + 2] *= 0.985
    yy = np.arange(H, dtype=np.float32)[:, None]
    for f in (1 / 3, 2 / 3):
        a *= (1 - np.exp(-((yy - H * f) / (H * 0.004)) ** 2) * 0.12)[..., None]
    img = to_img(rimmed(a, W * 0.04, 1.0, 0.82))
    d = ImageDraw.Draw(img, "RGBA")
    ink = (58, 38, 24)

    def write(text, x, y, px, max_w, bold=False):
        f = kai(px, bold)
        cx = x
        for ch in text:
            wch = f.getlength(ch)
            if cx + wch > x + max_w and ch not in "，。、；：？！」』）…":
                cx = x
                y += px * 1.5
            d.text((cx + (rng.random() - 0.5) * px * 0.06, y + (rng.random() - 0.5) * px * 0.08), ch, font=f, fill=ink + (int(210 + rng.random() * 45),))
            cx += wch * (0.97 + rng.random() * 0.06)
        return y + px * 1.5

    y = write(ed["paper"] + "　" + ed["date"], W * 0.5, H * 0.05, H * 0.022, W * 0.42)
    y = write(ed["headline"], W * 0.08, y + H * 0.02, H * 0.05, W * 0.84, True)
    d.line([(W * 0.08, y - H * 0.012), (W * 0.6, y - H * 0.012)], fill=ink, width=4)
    y = write(ed["sub"], W * 0.08, y, H * 0.024, W * 0.84)
    if pictured(ed):
        pw, ph = int(W * 0.5), int(H * 0.22)
        pic, _ = picture(ed, pw, ph, rng, "sketch")
        place(img, pic, W * 0.42, y + H * 0.01, (80, 70, 64))
        d = ImageDraw.Draw(img, "RGBA")
        yb = y + H * 0.02
        for p in ed["body"]:
            yb = write("　　" + p, W * 0.08, yb, H * 0.024, W * 0.32 if yb < y + ph + H * 0.02 else W * 0.84)
        yb = max(yb, y + ph + H * 0.04)
    else:
        yb = y + H * 0.025
        room = H * 0.79 - yb - len(ed.get("more", [])) * H * 0.038
        fb = largest(kai, lambda f: para_h(ed["body"], f, W * 0.82, 1.5, H * 0.006) <= room, H * 0.04, H * 0.024)
        for p in ed["body"]:
            yb = write("　　" + p, W * 0.08, yb, fb.size, W * 0.84) + H * 0.006
    for t in ed.get("more", []):
        yb = write("附記：" + t, W * 0.08, yb + H * 0.005, H * 0.022, W * 0.84)
    write("—— " + ed["paper"], W * 0.55, max(yb + H * 0.03, H * 0.82), H * 0.024, W * 0.4)
    cx, cy, r = W * 0.22, H * 0.9, W * 0.05
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(150, 30, 26, 220))
    return img


MEDIA = {"泥板": clay_page, "石碑": stele_page, "竹簡": bamboo_page, "紙莎草": papyrus_page, "羊皮紙": parchment_page,
         "邸報": gazette_page, "手抄新聞信": letter_page}
# (what a batch may write on - the prompt's list; the three not here are the newspaper's own pages)
MEDIUMS = list(MEDIA) + ["報紙", "傳單", "手抄"]


def era_age(order):
    """How yellowed a paper of `order` is when its edition doesn't say: as the hand-set editions' run."""
    pts = sorted((float(e["order"]), float(e["age"])) for e in EDITIONS if "age" in e and not e.get("rough"))
    return float(np.interp(order, [p[0] for p in pts], [p[1] for p in pts], left=1.0, right=pts[-1][1]))


def handbill_head(d, ed, W, H, ink):
    """A notice put out when there's no paper any more: a black band, a red stamp, typed lines."""
    top, bot = H * 0.03, H * 0.1
    d.rectangle([W * 0.04, top, W * 0.96, bot], fill=ink)
    f = serif(H * 0.05, 900)
    t = ed["paper"]
    d.text(((W - f.getlength(t)) / 2, top + (bot - top - f.size) / 2 - f.size * 0.1), t, font=f, fill=(236, 228, 210))
    fs = serif(H * 0.017, 500)
    d.text((W * 0.05, bot + H * 0.01), ed["date"] + "　各區張貼　請互相轉告", font=fs, fill=ink)
    cx, cy, r = W * 0.84, bot + H * 0.05, H * 0.035
    red = (170, 30, 26, 200)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=red, width=max(3, int(H * 0.003)))
    fr = serif(H * 0.022, 900)
    stamp = "緊急" if ed.get("story") else "公告"
    d.text((cx - fr.getlength(stamp) / 2, cy - fr.size * 0.6), stamp, font=fr, fill=red)
    y = bot + H * 0.04
    d.line([(W * 0.04, y), (W * 0.96, y)], fill=ink, width=max(2, int(H * 0.002)))
    return y


def side_column(d, ed, x0, y0, x1, y1, ink, rng):
    """The column on the right of the lower half: short notices of the day (only their headings legible)."""
    era = ed["order"]
    if era < 1800:
        heads = ["市價", "船期", "告白"]
    elif era < 1900:
        heads = ["市況", "船期", "告白"]
    elif not ed.get("story"):
        heads = ["天氣", "市況", "廣告"]
    else:
        heads = ["天氣", "渡石班次", "時間行情"]
    # (a handbill when time went wrong carries the way out; an older one, its town's notices)
    if (ed.get("rough") or ed.get("medium") == "傳單") and ed.get("story"):
        heads = ["避難路線", "異常地區", "尋人"]
    fh = serif((y1 - y0) * 0.04, 800)
    small = (y1 - y0) * 0.026
    y = y0
    step = (y1 - y0) / len(heads)
    for i, h in enumerate(heads):
        d.rectangle([x0, y + small * 0.4, x1, y + step - small * 0.6], outline=ink + (200,), width=max(1, int((x1 - x0) * 0.004)))
        d.text((x0 + (x1 - x0 - fh.getlength(h)) / 2, y + small * 0.9), h, font=fh, fill=ink)
        greek(d, x0 + small, y + small * 1.2 + fh.size * 1.3, x1 - small, y + step - small * 1.2, rng, ink, small * 1.25)
        y += step


def hand_page(img, d, ed, W, H, rng):
    """The last one, copied out by hand: ruled lines, the words written in ink, a sketch of what was seen."""
    # (Ruled notebook paper and blue ink belong to the last days; a family record of the ninth century,
    # also copied by hand, is written in brown-black ink on plain paper, so an old hand page keeps neither
    # the rules nor the margin line.)
    modern = float(ed["order"]) >= 1900
    blue = (32, 38, 62) if modern else (52, 36, 24)
    if modern:
        for k in range(40):
            y = H * (0.06 + k * 0.024)
            d.line([(W * 0.04, y), (W * 0.96, y)], fill=(120, 140, 170, 60), width=2)
        d.line([(W * 0.1, 0), (W * 0.1, H)], fill=(170, 60, 50, 70), width=2)

    def write(text, x, y, px, bold=False, max_w=None):
        f = kai(px, bold)
        cx = x
        lines = 1
        for ch in text:
            wch = f.getlength(ch)
            if max_w and cx + wch > x + max_w and ch not in "，。、；：？！」』）…":
                cx = x
                y += px * 1.5
                lines += 1
            jx, jy = (rng.random() - 0.5) * px * 0.08, (rng.random() - 0.5) * px * 0.1
            d.text((cx + jx, y + jy), ch, font=f, fill=blue + (int(200 + rng.random() * 55),))
            cx += wch * (0.96 + rng.random() * 0.08)
        return y + px * 1.5

    # (The heading wraps like the rest: a night-shift book or a council's minutes names itself and its date
    # at length - 「東岸借時療養院夜班簿　十二月三十一日，夜班交班紀要」 - and ran off the right edge.)
    y = write(ed["paper"] + ("（" + ed["issue"] + "）" if ed.get("issue") else "　" + ed["date"]), W * 0.13, H * 0.035, H * 0.03,
              False, W * 0.82)
    y = write(ed["headline"], W * 0.13, y + H * 0.01, H * 0.06, True, W * 0.8)
    y = write(ed["sub"], W * 0.13, y, H * 0.022, False, W * 0.8)
    if pictured(ed):
        py0 = y + H * 0.01
        pw, ph = int(W * 0.8), int(H * 0.3)
        pic, _ = picture(ed, pw, ph, rng)
        graphite = Image.new("RGB", pic.size, (70, 70, 78))
        img.paste(graphite, (int(W * 0.13), int(py0)), ImageChops.invert(pic))
        d = ImageDraw.Draw(img, "RGBA")
        y = py0 + ph + H * 0.03
        px = H * 0.022
    else:
        y += H * 0.03
        px = largest(kai, lambda f: para_h(ed["body"], f, W * 0.78, 1.5, H * 0.01) <= H * 0.93 - y, H * 0.036, H * 0.022).size
    for p in ed["body"]:
        y = write("　　" + p, W * 0.13, y, px, False, W * 0.8) + H * 0.01
    for _ in range(6):
        x, yy = rng.random() * W, rng.random() * H
        r = W * (0.01 + rng.random() * 0.03)
        d.ellipse([x - r, yy - r * 0.6, x + r, yy + r * 0.6], fill=blue + (18,))
    return img.resize(PAGE, Image.LANCZOS)


# ------------------------------------------------------------------ the paper's shape

def template_lattice():
    """The user's folded sheet's top layer: its 4 x 4 corners, rows from the fold out (x, y, z) - found by
    where they sit on its picture (the top layer has the picture's upper half; a corner doubled by the
    sheet's thickness counts its upper side)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=ARGS["news"])
    me = bpy.data.objects["Plane"].data
    uv = me.uv_layers.active.data
    best = {}
    for poly in me.polygons:
        for li, vi in zip(poly.loop_indices, poly.vertices):
            u, v = uv[li].uv
            if v < 0.5:
                continue
            key = (round(v * 6), round(u * 3))
            co = tuple(me.vertices[vi].co)
            if key not in best or co[2] > best[key][2]:
                best[key] = co
    vs = sorted({k[0] for k in best})
    us = sorted({k[1] for k in best})
    lat = np.array([[best[(v, u)] for u in us] for v in vs], np.float64)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    return lat


def catmull(p0, p1, p2, p3, t):
    return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)


def sample(lat, u, v):
    """The lattice's surface at (u, v), 0..1 each, smoothly between its corners."""
    def row_at(r, u):
        x = u * 3
        i = min(2, int(x))
        t = x - i
        pts = [lat[r][max(0, min(3, i + k))] for k in (-1, 0, 1, 2)]
        return catmull(*pts, t)
    y = v * 3
    j = min(2, int(y))
    t = y - j
    rows = [row_at(max(0, min(3, j + k)), u) for k in (-1, 0, 1, 2)]
    return catmull(*rows, t)


def sheet_mesh(rng):
    lat = template_lattice()
    W, Hf = SHEET[0], SHEET[1] / 2
    nu, nv = 22, 15
    xs = lat[:, :, 0]
    ys = lat[:, :, 1]
    x0, x1 = xs.min(), xs.max()
    y0, y1 = ys.min(), ys.max()
    bumps = [(rng.random(), rng.random(), 0.08 + rng.random() * 0.15, (rng.random() - 0.3) * CRUMPLE) for _ in range(9)]

    def lift(u, v):
        h = sum(a * math.exp(-((u - bu) ** 2 + (v - bv) ** 2) / (2 * r * r)) for bu, bv, r, a in bumps)
        corner = max(0.0, 1.0 - math.hypot(1.0 - u, 1.0 - v) / 0.45) ** 2 * CURL
        edge = max(0.0, v - 0.8) / 0.2 * 0.004
        return max(0.0, h) + corner + edge

    verts, faces, uvs = [], [], []

    def add_grid(sign):
        base = len(verts)
        for j in range(nv + 1):
            for i in range(nu + 1):
                u, v = i / nu, j / nv
                p = sample(lat, u, v)
                x = (p[0] - x0) / (x1 - x0) * W - W / 2
                y = (p[1] - y0) / (y1 - y0) * Hf - Hf / 2
                if sign > 0:
                    z = GAP * 2 + lift(u, v)
                else:
                    z = max(0.0, lift(u, v) * 0.15)
                verts.append((x, y, z))
                t = 0.5 - v * 0.5 if sign > 0 else 0.5 + v * 0.5
                uvs.append((u, 1.0 - t))
        for j in range(nv):
            for i in range(nu):
                a = base + j * (nu + 1) + i
                b, c, d = a + 1, a + nu + 2, a + nu + 1
                faces.append((a, b, c, d) if sign > 0 else (a, d, c, b))
        return base

    top = add_grid(1)
    bot = add_grid(-1)
    # (the fold: a half round from the bottom layer's edge up to the top's, at the page's middle)
    seg = 6
    ring = []
    for k in range(seg + 1):
        a = math.pi * (0.5 + k / seg)
        ring_row = []
        for i in range(nu + 1):
            pt = np.array(verts[top + i])
            pb = np.array(verts[bot + i])
            mid = (pt + pb) / 2
            r = (pt[2] - pb[2]) / 2
            verts.append((mid[0], mid[1] + math.cos(a) * r * 1.2, mid[2] - math.sin(a) * r))
            uvs.append((i / nu, 0.5 + (0.004 if k > seg / 2 else -0.004)))
            ring_row.append(len(verts) - 1)
        ring.append(ring_row)
    for k in range(seg):
        for i in range(nu):
            a, b = ring[k][i], ring[k][i + 1]
            c, d = ring[k + 1][i + 1], ring[k + 1][i]
            faces.append((a, d, c, b))
    return verts, faces, uvs


def build_mesh(page_path, rng):
    verts, faces, uvs = sheet_mesh(rng)
    me = bpy.data.meshes.new("newspaper")
    me.from_pydata(verts, [], faces)
    me.update()
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li, vi in zip(poly.loop_indices, poly.vertices):
            uvl.data[li].uv = uvs[vi]
    obj = bpy.data.objects.new("newspaper", me)
    bpy.context.scene.collection.objects.link(obj)
    for p in me.polygons:
        p.use_smooth = True
    mat = bpy.data.materials.new("newspaper")
    mat.use_nodes = True
    mat.use_backface_culling = False
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(page_path)
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.92
    me.materials.append(mat)
    return obj


def slab_mesh(page_path, rng):
    """A tablet: a slab with rounded edges, a little uneven, the page over its face (and its back), its
    sides the page's rim."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= SLAB[0]
        v.co.y *= SLAB[1]
        v.co.z = (v.co.z + 0.5) * SLAB[2]
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=SLAB[2] * 0.3, segments=3, affect="EDGES")
    for v in bm.verts:
        v.co.x += (rng.random() - 0.5) * 0.003
        v.co.y += (rng.random() - 0.5) * 0.003
    bm.normal_update()
    uvl = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        n = f.normal
        for loop in f.loops:
            p = loop.vert.co
            u = min(0.997, max(0.003, p.x / SLAB[0] + 0.5))
            v = min(0.997, max(0.003, p.y / SLAB[1] + 0.5))
            if abs(n.z) > 0.6:
                loop[uvl].uv = (u, v)
            elif abs(n.x) > abs(n.y):
                loop[uvl].uv = (0.004 if n.x < 0 else 0.996, v)
            else:
                loop[uvl].uv = (u, 0.004 if n.y < 0 else 0.996)
    me = bpy.data.meshes.new("slab")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("slab", me)
    bpy.context.scene.collection.objects.link(obj)
    mat = bpy.data.materials.new("slab")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(page_path)
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.95
    me.materials.append(mat)
    return obj


def export(obj, path):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True,
                              export_texcoords=True, export_normals=True, export_materials="EXPORT",
                              export_image_format="JPEG", export_jpeg_quality=86)


LOSSY_IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=1
compress/lossy_quality=0.8
mipmaps/generate=false
"""


def lossy(path):
    """The page imported lossy (WebP), not lossless: a few hundred of them would be a few hundred MB on the
    web otherwise (Godot fills in the rest of the .import the first time it imports it)."""
    imp = path + ".import"
    if not os.path.exists(imp):
        open(imp, "w").write(LOSSY_IMPORT)
        return
    text = open(imp).read()
    text = re.sub(r"compress/mode=\d", "compress/mode=1", text)
    text = re.sub(r"compress/lossy_quality=[0-9.]+", "compress/lossy_quality=0.8", text)
    open(imp, "w").write(text)


def main():
    out = ARGS["out"]
    pages = ARGS["pages"]
    os.makedirs(out, exist_ok=True)
    os.makedirs(pages, exist_ok=True)
    made = []
    only = set(ARGS["only"].split(",")) if "only" in ARGS else None
    for ed in EDITIONS:
        if ARGS.get("pages_too", "1") == "0" or (only and ed["id"] not in only):
            continue
        img = page(ed)
        path = os.path.join(pages, ed["id"] + ".jpg")
        img.save(path, quality=84)
        lossy(path)
        made.append(img)
        print("WROTE", ed["id"], os.path.getsize(path))
    if only is None:
        # (each model's own picture: the first page on such a thing, small - the game puts each edition's
        # full page on it)
        for name, medium, build in (("newspaper", "報紙", build_mesh), ("slab", "泥板", slab_mesh)):
            first = next(e for e in EDITIONS if e.get("medium", "報紙") == medium)
            small = os.path.join(out, name + "_page.jpg")
            Image.open(os.path.join(pages, first["id"] + ".jpg")).resize((PAGE[0] // 4, PAGE[1] // 4), Image.LANCZOS).save(small, quality=80)
            obj = build(small, np.random.default_rng(7))
            glb = os.path.join(out, name + ".glb")
            export(obj, glb)
            bpy.data.objects.remove(obj)
            os.remove(small)
            print("WROTE", name + ".glb", os.path.getsize(glb))
        json.dump({"size": [SHEET[0], SHEET[1] / 2], "slab": list(SLAB), "page": list(PAGE)},
                  open(os.path.join(out, "newspaper.json"), "w"), indent=1)
    if "sheet" in ARGS:
        cols = 4
        tw = 300
        th = int(tw * PAGE[1] / PAGE[0])
        rows = math.ceil(len(made) / cols)
        board = Image.new("RGB", (cols * (tw + 10) + 10, rows * (th + 10) + 10), (30, 28, 26))
        for i, im in enumerate(made):
            board.paste(im.resize((tw, th), Image.LANCZOS), (10 + (i % cols) * (tw + 10), 10 + (i // cols) * (th + 10)))
        board.save(ARGS["sheet"])


main()
