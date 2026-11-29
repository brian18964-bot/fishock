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
    headline, the story, the columns round it, and a picture of the event - and how it's printed
    changes with the times: a line engraving until 1900, a halftone photograph after, a coloured
    masthead once papers had them, a handbill when time went wrong, and a pencil sketch on the last,
    hand-copied one; the paper yellows and stains with age.

  bpyenv/bin/python tools/make_newspaper_assets.py -- news=Newspaper.fbx out=assets/models/news \\
      pages=assets/ui/news [sheet=OUT.png] [pages_too=0]

writes OUT/newspaper.glb (its picture: the first edition's page, small - the game puts each edition's
page on it), PAGES/<id>.jpg (each edition's front page - pages_too=0 leaves them as they are and makes only the
paper) and OUT/newspaper.json (its size, m). Fonts: Noto Serif TC
(OFL, a variable font - the type) and LXGW WenKai TC (OFL - the handwriting), from FONT_CACHE (default
/tmp/fishock-fonts).
"""
import json
import math
import os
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


def picture(ed, w, h, rng):
    s = Scene(w, h, 225)
    SCENES[ed["pic"]](s, rng)
    if ed.get("hand"):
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
            d.text((bx0 + (W * 0.15 - fs.getlength(text)) / 2, (top + bot - fs.size) / 2), text, font=fs, fill=ink)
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


def page(ed):
    # (each edition its own dice, the same every run)
    rng = np.random.default_rng(sum(ord(c) * 131 ** i for i, c in enumerate(ed["id"])) % (2 ** 31))
    W, H = PAGE[0] * SS, PAGE[1] * SS
    age = float(ed.get("age", 0.5))
    rough = bool(ed.get("rough"))
    hand = bool(ed.get("hand"))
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
    side_column(d, ed, W * 0.67, H * 0.515, W * 0.96, H * 0.97, ink, rng)
    out = img.resize(PAGE, Image.LANCZOS)
    if ed["order"] < 1800:
        out = out.filter(ImageFilter.GaussianBlur(0.35))
    return out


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
    d.text((cx - fr.getlength("緊急") / 2, cy - fr.size * 0.6), "緊急", font=fr, fill=red)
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
    if ed.get("rough"):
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
    blue = (32, 38, 62)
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

    y = write(ed["paper"] + "（" + ed["issue"] + "）", W * 0.13, H * 0.035, H * 0.03)
    y = write(ed["headline"], W * 0.13, y + H * 0.01, H * 0.06, True, W * 0.8)
    y = write(ed["sub"], W * 0.13, y, H * 0.022, False, W * 0.8)
    py0 = y + H * 0.01
    pw, ph = int(W * 0.8), int(H * 0.3)
    pic, _ = picture(ed, pw, ph, rng)
    graphite = Image.new("RGB", pic.size, (70, 70, 78))
    img.paste(graphite, (int(W * 0.13), int(py0)), ImageChops.invert(pic))
    d = ImageDraw.Draw(img, "RGBA")
    y = py0 + ph + H * 0.03
    for p in ed["body"]:
        y = write("　　" + p, W * 0.13, y, H * 0.022, False, W * 0.8) + H * 0.01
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


def main():
    out = ARGS["out"]
    pages = ARGS["pages"]
    os.makedirs(out, exist_ok=True)
    os.makedirs(pages, exist_ok=True)
    made = []
    for ed in EDITIONS:
        if ARGS.get("pages_too", "1") == "0":
            continue
        img = page(ed)
        path = os.path.join(pages, ed["id"] + ".jpg")
        img.save(path, quality=84)
        made.append(img)
        print("WROTE", ed["id"], os.path.getsize(path))
    # (the paper's own picture: the first edition's page, small - the game puts each edition's full page on it)
    small = os.path.join(out, "newspaper_page.jpg")
    Image.open(os.path.join(pages, EDITIONS[0]["id"] + ".jpg")).resize((PAGE[0] // 4, PAGE[1] // 4), Image.LANCZOS).save(small, quality=80)
    obj = build_mesh(small, np.random.default_rng(7))
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    glb = os.path.join(out, "newspaper.glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_apply=True,
                              export_texcoords=True, export_normals=True, export_materials="EXPORT",
                              export_image_format="JPEG", export_jpeg_quality=86)
    json.dump({"size": [SHEET[0], SHEET[1] / 2], "page": list(PAGE)}, open(os.path.join(out, "newspaper.json"), "w"), indent=1)
    os.remove(small)
    print("WROTE newspaper.glb", os.path.getsize(glb))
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
