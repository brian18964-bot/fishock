"""The books (user request: "書跟硬幣一樣之後會有功能 ... 書的樣式你要改變 ... 依照這兩個模板做書的樣式，封面
依照經典著作去製作10-20款書籍") - made our own from the two book sets the user gave (a set of ten
hardcovers, book.blend, and a set of slim books, Books.fbx). The originals - their models, their
pictures (photographs of real old books) - are never committed; only what this makes (user request:
"使用前都要透過我們自己的修正，變成我們的資產").

What's ours:
  - two kinds of book, each its own shape made from one of the sets:
      "thread" (線裝) - from the slim book: its rounded back flattened, its boards cut back flush with
        the pages, thinner and taller, bound on the right as an old Chinese book is - four stitch holes
        and the thread round the back, the title on a paper slip (題簽) on the left of the cover;
      "hard" (精裝) - from one of the ten hardcovers (each book its own of them, by its proportions):
        the rounded back and the boards kept, its corners worn a little, bound on the left - leather,
        gilt frame and tooling, raised bands on the back, the title in gilt;
  - every face given new texture co-ordinates of our own, laid out on one picture per book (front,
    back, the back strip, the page edges, the inner paper, the boards' edges);
  - every picture drawn here: the classics' covers (assets/data/books.json - their titles, authors and
    a motif of each drawn as line art: mountains and sea for the 山海經, the yin and yang for the 道德經,
    a galley for the Odyssey, the planets round the sun for Copernicus, the tree of life for Darwin...),
    aged - stained, rubbed, darkened at the edges;
  - each book lying on its back (front cover up), its middle over the origin and its underside on it, at
    a real book's size.

  bpyenv/bin/python tools/make_book_assets.py -- hard=book.blend thread=Books.fbx \\
      out=assets/models/book covers=assets/ui/books [sheet=OUT.png]

writes OUT/book_<id>.glb, COVERS/<id>.jpg (the front cover, for the game's pages) and OUT/books.json
(each book's size, m). Fonts: LXGW WenKai TC (OFL) from FONT_CACHE (default /tmp/fishock-fonts -
tools/subset_font.py fetches it there), Philosopher (OFL, assets/fonts) for the Latin.
"""
import json
import math
import os
import random
import sys

import bpy
import bmesh  # (only there once bpy is)
import numpy as np
from mathutils import Matrix
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARGS = dict(a.split("=", 1) for a in sys.argv[sys.argv.index("--") + 1:])
FONTS = os.environ.get("FONT_CACHE", "/tmp/fishock-fonts")
KAI = os.path.join(FONTS, "LXGWWenKaiTC-Regular.ttf")
KAI_BOLD = os.path.join(FONTS, "LXGWWenKaiTC-Bold.ttf")
LATIN = os.path.join(ROOT, "assets", "fonts", "Philosopher-Latin.ttf")
BOOKS = json.load(open(os.path.join(ROOT, "assets", "data", "books.json")))

ATLAS = 1024
SS = 2
GILT = (214, 170, 86)
# (a thread-bound book's size, m - each a little its own; a hardcover's height)
THREAD = (0.158, 0.248, 0.017)
HARD_HIGH = (0.215, 0.27)
HARD_ASPECT = (0.66, 0.76)
HARD_THICK = 0.045
SIZE_JITTER = 0.05
# (the hardcover shapes of the set, by name - all but the one lying sideways, book9)
HARD_SHAPES = ["book1", "book2", "book3", "book4", "book5", "book6", "book7", "book8", "book10"]
COVER_PX = 300


# ------------------------------------------------------------------ drawing helpers

def rgb(c, k=1.0):
    return tuple(int(max(0, min(255, round(v * 255 * k)))) for v in c[:3])


def font(path, px):
    return ImageFont.truetype(path, max(6, int(px)))


def noise(w, h, rng, scale, octaves=3):
    """Smooth value noise, 0..1, (h, w)."""
    out = np.zeros((h, w), np.float32)
    amp = 1.0
    total = 0.0
    for o in range(octaves):
        cells = max(2, int(scale * (2 ** o)))
        g = rng.random((cells + 1, cells + 1)).astype(np.float32)
        img = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += np.asarray(img, np.float32) / 255.0 * amp
        total += amp
        amp *= 0.5
    return out / total


def grained(base, w, h, rng, grain=0.08, mottle=0.12, fibres=0):
    """A surface of `base` colour: fine grain, broad mottling, now and then a fibre."""
    a = np.ones((h, w, 3), np.float32) * np.array(base, np.float32)
    fine = rng.random((h, w)).astype(np.float32)
    fine = np.asarray(Image.fromarray((fine * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    broad = noise(w, h, rng, 4)
    a *= (1.0 + (fine[..., None] - 0.5) * grain * 2.0) * (1.0 + (broad[..., None] - 0.5) * mottle * 2.0)
    img = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))
    if fibres:
        d = ImageDraw.Draw(img, "RGBA")
        for _ in range(fibres):
            x, y = rng.random() * w, rng.random() * h
            ang = rng.random() * math.pi
            ln = 4 + rng.random() * 14
            k = 1.08 if rng.random() < 0.5 else 0.9
            d.line([(x, y), (x + math.cos(ang) * ln, y + math.sin(ang) * ln)], fill=rgb(base, k) + (70,), width=1)
    return img


def aged(img, rng, amount=1.0, edge=0.35):
    """Darkened toward its edges, a few stains, rubbed bright here and there."""
    w, h = img.size
    a = np.asarray(img, np.float32) / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = np.minimum(xx, w - 1 - xx) / (w * 0.5)
    dy = np.minimum(yy, h - 1 - yy) / (h * 0.5)
    rim = np.clip(np.minimum(dx, dy) * 6.0, 0, 1)
    a *= (1.0 - edge * amount * (1.0 - rim))[..., None]
    stain = noise(w, h, rng, 3, 4)
    st = np.clip((stain - 0.62) * 4.0, 0, 1) * 0.22 * amount
    a *= (1.0 - st[..., None] * np.array([0.6, 0.75, 1.0]))
    rub = np.clip((noise(w, h, rng, 9, 2) - 0.7) * 5.0, 0, 1) * 0.12 * amount
    a = a + rub[..., None] * (1.0 - a) * 0.6
    return Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))


def put(img, layer_mask, colour, alpha=1.0, rough=None, rng=None):
    """`colour` laid on `img` through `layer_mask` (L) - as gilt or ink, rubbed by `rough` (0..1)."""
    w, h = img.size
    m = np.asarray(layer_mask, np.float32) / 255.0 * alpha
    if rough:
        m *= 1.0 - np.clip((noise(w, h, rng, 14, 2) - (1.0 - rough)) * 4.0, 0, 1)
    tex = noise(w, h, rng, 30, 2) if rng is not None else np.ones((h, w), np.float32) * 0.5
    col = np.array(colour, np.float32)[None, None, :] * (0.85 + tex[..., None] * 0.3)
    a = np.asarray(img, np.float32)
    a = a * (1.0 - m[..., None]) + col * m[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def text_fit(text, path, max_w, max_px):
    px = max_px
    while px > 8:
        f = font(path, px)
        if f.getlength(text) <= max_w:
            return f
        px -= 2
    return font(path, 8)


def vertical(d, text, x, y0, y1, path, fill, max_px):
    """`text` down from y0 to y1, centred on x, each character under the last."""
    n = max(1, len(text))
    px = min(max_px, (y1 - y0) / n * 0.92)
    f = font(path, px)
    step = (y1 - y0) / n if n > 1 else 0
    y = y0 + (step - px) * 0.5 if n > 1 else (y0 + y1 - px) * 0.5
    for ch in text:
        w = f.getlength(ch)
        d.text((x - w * 0.5, y), ch, font=f, fill=fill)
        y += step if n > 1 else 0


# ------------------------------------------------------------------ the motifs (line art on a mask)

def _wave_row(d, x0, x1, y, step, lw):
    x = x0
    while x < x1:
        d.arc([x, y, x + step, y + step * 0.7], 180, 360, fill=255, width=lw)
        x += step


def motif(d, name, box, rng):
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    u = min(w, h) / 100.0
    lw = max(1, int(1.8 * u))
    P = lambda fx, fy: (x0 + fx * w, y0 + fy * h)
    if name == "shanhai":
        d.ellipse([P(0.72, 0.08)[0], P(0, 0.08)[1], P(0.72, 0)[0] + 16 * u, P(0, 0.08)[1] + 16 * u], outline=255, width=lw)
        for peak, base, top in [(0.22, 0.62, 0.32), (0.48, 0.66, 0.16), (0.74, 0.62, 0.36)]:
            d.line([P(peak - 0.24, base), P(peak, top), P(peak + 0.24, base)], fill=255, width=lw, joint="curve")
            for k in range(1, 4):
                d.line([P(peak - 0.02 * k, top + 0.07 * k), P(peak + 0.05 - 0.02 * k, top + 0.12 * k)], fill=255, width=max(1, lw // 2))
        for r in range(4):
            _wave_row(d, x0 + (r % 2) * 6 * u, x1, y0 + h * (0.7 + r * 0.07), 12 * u, max(1, lw - 1))
        bx, by = P(0.3, 0.14)
        d.line([(bx - 6 * u, by), (bx, by + 3 * u), (bx + 6 * u, by - 1 * u)], fill=255, width=lw)
    elif name == "reeds":
        for r in range(3):
            yy = y0 + h * (0.84 + r * 0.05)
            pts = [(x0 + w * t / 20.0, yy + math.sin(t * 1.3 + r) * 2 * u) for t in range(21)]
            d.line(pts, fill=255, width=max(1, lw - 1))
        for i in range(6):
            bx = x0 + w * (0.12 + i * 0.15)
            bend = (rng.random() - 0.5) * 0.18 * w
            pts = [(bx + bend * (t / 10.0) ** 2, y0 + h * (0.86 - 0.7 * t / 10.0)) for t in range(11)]
            d.line(pts, fill=255, width=lw)
            tx, ty = pts[-1]
            for k in range(7):
                a = -math.pi / 2 + (k - 3) * 0.28
                d.line([(tx, ty + k * 2 * u), (tx + math.cos(a) * 9 * u, ty + k * 2 * u + math.sin(a) * 4 * u + 6 * u)], fill=255, width=max(1, lw // 2))
            for k in range(2):
                sx, sy = pts[4 + k * 3]
                sgn = 1 if (i + k) % 2 else -1
                d.line([(sx, sy), (sx + sgn * 14 * u, sy + 10 * u), (sx + sgn * 22 * u, sy + 24 * u)], fill=255, width=max(1, lw - 1), joint="curve")
        bx, by = P(0.78, 0.72)
        d.ellipse([bx - 9 * u, by - 4 * u, bx + 9 * u, by + 4 * u], fill=255)
        d.line([(bx - 6 * u, by), (bx - 11 * u, by - 9 * u)], fill=255, width=lw)
        d.ellipse([bx - 14 * u, by - 13 * u, bx - 8 * u, by - 7 * u], fill=255)
    elif name == "slips":
        n = 7
        sw = w / (n * 1.25)
        for i in range(n):
            sx = x0 + w * 0.06 + i * sw * 1.25
            d.rounded_rectangle([sx, y0 + h * 0.05, sx + sw, y1 - h * 0.05], radius=sw * 0.3, outline=255, width=lw)
            y = y0 + h * 0.1
            while y < y1 - h * 0.12:
                if rng.random() < 0.85:
                    d.line([(sx + sw * 0.3, y), (sx + sw * 0.7, y + sw * 0.2)], fill=255, width=max(1, lw - 1))
                y += sw * 0.55
        for fy in (0.24, 0.76):
            pts = [(x0 + w * t / 30.0, y0 + h * fy + math.sin(t * 0.9) * 1.5 * u) for t in range(31)]
            d.line(pts, fill=255, width=lw)
    elif name == "taiji":
        r = min(w, h) * 0.32
        ty = y0 + h * 0.4
        d.pieslice([cx - r, ty - r, cx + r, ty + r], 90, 270, fill=255)
        d.ellipse([cx - r / 2, ty - r, cx + r / 2, ty], fill=255)
        d.ellipse([cx - r / 2, ty, cx + r / 2, ty + r], fill=0)
        d.ellipse([cx - r / 8, ty - r / 2 - r / 8, cx + r / 8, ty - r / 2 + r / 8], fill=0)
        d.ellipse([cx - r / 8, ty + r / 2 - r / 8, cx + r / 8, ty + r / 2 + r / 8], fill=255)
        d.ellipse([cx - r, ty - r, cx + r, ty + r], outline=255, width=lw)
        for k in range(3):
            yy = ty + r + h * (0.1 + k * 0.07)
            pts = [(x0 + w * (0.1 + 0.8 * t / 24.0), yy + math.sin(t * 0.8 + k) * 2.5 * u) for t in range(25)]
            d.line(pts, fill=255, width=max(1, lw - 1))
    elif name == "formation":
        for i in range(9):
            a = math.pi * (0.15 + 0.7 * i / 8.0)
            px, py = cx - math.cos(a) * w * 0.36, y0 + h * 0.62 - math.sin(a) * h * 0.4
            s = 5 * u
            d.rectangle([px - s, py - s, px + s, py + s], outline=255, width=lw)
            d.line([(px, py - s), (px, py - s * 2.6)], fill=255, width=max(1, lw - 1))
            d.polygon([(px, py - s * 2.6), (px + s * 1.4, py - s * 2.2), (px, py - s * 1.8)], fill=255)
        for sgn in (-1, 1):
            a, b = P(0.5 - 0.22 * sgn, 0.95), P(0.5 + 0.18 * sgn, 0.6)
            d.line([a, b], fill=255, width=lw)
            d.polygon([b, (b[0] + 6 * u * sgn, b[1] + 2 * u), (b[0] + 1 * u * sgn, b[1] - 8 * u)], fill=255)
    elif name == "herb":
        stem = [(cx + math.sin(t * 0.5) * 3 * u, y0 + h * (0.72 - 0.6 * t / 10.0)) for t in range(11)]
        d.line(stem, fill=255, width=lw)
        for k in range(2, 10, 2):
            sx, sy = stem[k]
            sgn = 1 if k % 4 else -1
            tip = (sx + sgn * 20 * u, sy - 6 * u)
            mid1 = (sx + sgn * 10 * u, sy - 9 * u)
            mid2 = (sx + sgn * 10 * u, sy + 1 * u)
            d.polygon([(sx, sy), mid1, tip, mid2], outline=255, fill=None, width=max(1, lw - 1))
            d.line([(sx, sy), tip], fill=255, width=1)
        fx, fy = stem[-1]
        for k in range(5):
            a = k * math.tau / 5
            d.ellipse([fx + math.cos(a) * 5 * u - 3.5 * u, fy + math.sin(a) * 5 * u - 3.5 * u,
                       fx + math.cos(a) * 5 * u + 3.5 * u, fy + math.sin(a) * 5 * u + 3.5 * u], outline=255, width=max(1, lw - 1))
        bx, by = stem[0]
        for k in range(6):
            a = math.pi / 2 + (k - 2.5) * 0.35
            ex, ey = bx + math.cos(a) * 16 * u, by + math.sin(a) * 20 * u
            d.line([(bx, by), (ex, ey)], fill=255, width=max(1, lw - 1))
            d.line([(ex, ey), (ex + (rng.random() - 0.5) * 8 * u, ey + 6 * u)], fill=255, width=1)
    elif name == "staff":
        a, b = P(0.12, 0.9), P(0.88, 0.1)
        d.line([a, b], fill=255, width=int(lw * 2.4))
        for t in (0.06, 0.12, 0.88, 0.94):
            px, py = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            d.line([(px - 4 * u, py - 4 * u), (px + 4 * u, py + 4 * u)], fill=255, width=int(lw * 1.6))
        for (fx, fy, r) in [(0.25, 0.3, 11), (0.72, 0.68, 13), (0.18, 0.78, 8), (0.82, 0.3, 7)]:
            px, py = P(fx, fy)
            for k in range(3):
                rr = r * u * (1 - k * 0.3)
                d.arc([px - rr, py - rr, px + rr, py + rr], 200 + k * 40, 520 - k * 20, fill=255, width=max(1, lw - 1))
            d.line([(px - r * 2 * u, py + r * u), (px + r * 1.6 * u, py + r * u)], fill=255, width=max(1, lw - 1))
    elif name == "cuneiform":
        d.rounded_rectangle([P(0.12, 0.08), P(0.88, 0.95)], radius=10 * u, outline=255, width=lw)
        sx, sy = P(0.5, 0.18)
        for k in range(8):
            a = k * math.pi / 4
            ln = 9 * u if k % 2 == 0 else 5 * u
            d.line([(sx, sy), (sx + math.cos(a) * ln, sy + math.sin(a) * ln)], fill=255, width=lw)
        for row in range(6):
            yy = y0 + h * (0.32 + row * 0.1)
            d.line([P(0.16, 0)[0], yy + 6 * u, P(0.84, 0)[0], yy + 6 * u], fill=255, width=1)
            x = x0 + w * 0.18
            while x < x0 + w * 0.8:
                if rng.random() < 0.5:
                    d.polygon([(x, yy - 2 * u), (x + 4 * u, yy), (x, yy + 2 * u)], fill=255)
                    d.line([(x + 3 * u, yy), (x + 8 * u, yy)], fill=255, width=max(1, lw - 1))
                    x += 10 * u
                else:
                    d.polygon([(x - 2 * u, yy - 4 * u), (x + 2 * u, yy - 4 * u), (x, yy)], fill=255)
                    d.line([(x, yy - 1 * u), (x, yy + 4 * u)], fill=255, width=max(1, lw - 1))
                    x += 6 * u
    elif name == "ship":
        hull = [P(0.1, 0.55), P(0.3, 0.66), P(0.7, 0.66), P(0.92, 0.5), P(0.86, 0.6), P(0.3, 0.6)]
        d.polygon([P(0.1, 0.55), P(0.25, 0.68), P(0.75, 0.68), P(0.93, 0.48), P(0.8, 0.6), P(0.2, 0.6)], fill=255)
        d.line([P(0.5, 0.6), P(0.5, 0.12)], fill=255, width=lw)
        d.polygon([P(0.3, 0.16), P(0.7, 0.16), P(0.72, 0.5), P(0.5, 0.46), P(0.28, 0.5)], outline=255, width=lw)
        for k in range(3):
            d.line([P(0.32, 0.25 + k * 0.08), P(0.68, 0.25 + k * 0.08)], fill=255, width=max(1, lw // 2))
        for k in range(7):
            ox = 0.28 + k * 0.07
            d.line([P(ox, 0.66), P(ox - 0.06, 0.82)], fill=255, width=max(1, lw - 1))
        for r in range(2):
            _wave_row(d, x0 + r * 6 * u, x1, y0 + h * (0.82 + r * 0.07), 12 * u, max(1, lw - 1))
    elif name == "cave":
        sx, sy = P(0.5, 0.13)
        d.ellipse([sx - 8 * u, sy - 8 * u, sx + 8 * u, sy + 8 * u], fill=255)
        for k in range(12):
            a = k * math.tau / 12
            d.line([(sx + math.cos(a) * 11 * u, sy + math.sin(a) * 11 * u), (sx + math.cos(a) * 16 * u, sy + math.sin(a) * 16 * u)], fill=255, width=max(1, lw - 1))
        d.polygon([P(0.14, 0.42), P(0.5, 0.28), P(0.86, 0.42)], outline=255, width=lw)
        d.line([P(0.12, 0.44), P(0.88, 0.44)], fill=255, width=lw)
        for fx in (0.22, 0.4, 0.6, 0.78):
            d.rectangle([P(fx - 0.04, 0.46), P(fx + 0.04, 0.48)], fill=255)
            for k in range(3):
                d.line([P(fx - 0.025 + k * 0.025, 0.5), P(fx - 0.025 + k * 0.025, 0.86)], fill=255, width=max(1, lw - 1))
            d.rectangle([P(fx - 0.045, 0.87), P(fx + 0.045, 0.9)], fill=255)
        d.line([P(0.1, 0.93), P(0.9, 0.93)], fill=255, width=lw)
    elif name == "compass":
        hx, hy = P(0.5, 0.08)
        la, lb = P(0.26, 0.86), P(0.74, 0.86)
        d.line([(hx, hy), la], fill=255, width=lw)
        d.line([(hx, hy), lb], fill=255, width=lw)
        d.ellipse([hx - 4 * u, hy - 4 * u, hx + 4 * u, hy + 4 * u], outline=255, width=lw)
        r = lb[0] - la[0]
        for c in (la, lb):
            d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=255, width=max(1, lw - 1))
        top = (cx, la[1] - r * math.sqrt(3) / 2)
        d.polygon([la, lb, top], outline=255, width=lw)
        d.line([(cx, la[1] + r * math.sqrt(3) / 2), top], fill=255, width=1)
    elif name == "fox":
        gx, gy = P(0.72, 0.18)
        d.line([P(0.45, 0.06), (gx, gy - 6 * u)], fill=255, width=lw)
        rows = [3, 3, 2, 2, 1]
        for ri, n in enumerate(rows):
            for k in range(n):
                px = gx + (k - (n - 1) / 2) * 7 * u
                py = gy + ri * 6 * u
                d.ellipse([px - 3.6 * u, py - 3.6 * u, px + 3.6 * u, py + 3.6 * u], outline=255, width=max(1, lw - 1))
        d.polygon([P(0.48, 0.08), P(0.6, 0.02), P(0.58, 0.14)], outline=255, width=max(1, lw - 1))
        fx, fy = P(0.36, 0.62)
        head = [(fx - 22 * u, fy - 4 * u), (fx - 18 * u, fy - 30 * u), (fx - 8 * u, fy - 12 * u), (fx + 8 * u, fy - 12 * u),
                (fx + 18 * u, fy - 30 * u), (fx + 22 * u, fy - 4 * u), (fx + 6 * u, fy + 22 * u), (fx, fy + 26 * u), (fx - 6 * u, fy + 22 * u)]
        d.polygon(head, outline=255, width=lw)
        d.ellipse([fx - 3 * u, fy + 21 * u, fx + 3 * u, fy + 27 * u], fill=255)
        for sgn in (-1, 1):
            d.ellipse([fx + sgn * 9 * u - 2.5 * u, fy - 1 * u, fx + sgn * 9 * u + 2.5 * u, fy + 4 * u], fill=255)
            d.line([(fx + sgn * 6 * u, fy + 12 * u), (fx + sgn * 24 * u, fy + 8 * u)], fill=255, width=1)
    elif name == "moonlamp":
        mx, my = P(0.7, 0.2)
        r = 16 * u
        d.ellipse([mx - r, my - r, mx + r, my + r], fill=255)
        d.ellipse([mx - r + 8 * u, my - r - 4 * u, mx + r + 8 * u, my + r - 4 * u], fill=0)
        for (fx, fy, s) in [(0.2, 0.12, 4), (0.38, 0.24, 3), (0.5, 0.08, 2.5), (0.86, 0.42, 3)]:
            px, py = P(fx, fy)
            d.polygon([(px, py - s * 2 * u), (px + s * 0.5 * u, py), (px, py + s * 2 * u), (px - s * 0.5 * u, py)], fill=255)
            d.polygon([(px - s * 2 * u, py), (px, py + s * 0.5 * u), (px + s * 2 * u, py), (px, py - s * 0.5 * u)], fill=255)
        lx, ly = P(0.42, 0.72)
        d.ellipse([lx - 22 * u, ly - 8 * u, lx + 14 * u, ly + 10 * u], outline=255, width=lw)
        d.polygon([(lx + 12 * u, ly - 2 * u), (lx + 34 * u, ly - 12 * u), (lx + 36 * u, ly - 9 * u), (lx + 12 * u, ly + 4 * u)], outline=255, width=lw)
        d.arc([lx - 32 * u, ly - 8 * u, lx - 16 * u, ly + 8 * u], 90, 270, fill=255, width=lw)
        d.rectangle([lx - 8 * u, ly - 13 * u, lx + 2 * u, ly - 8 * u], outline=255, width=lw)
        d.rectangle([lx - 16 * u, ly + 10 * u, lx + 8 * u, ly + 14 * u], outline=255, width=lw)
        d.polygon([(lx + 35 * u, ly - 12 * u), (lx + 32 * u, ly - 24 * u), (lx + 37 * u, ly - 30 * u), (lx + 40 * u, ly - 20 * u)], fill=255)
    elif name == "rings":
        for k in range(8):
            rw = w * (0.44 - k * 0.048)
            rh = rw * 0.28
            yy = y0 + h * (0.14 + k * 0.095)
            d.ellipse([cx - rw, yy - rh, cx + rw, yy + rh], outline=255, width=max(1, lw - (1 if k > 4 else 0)))
        fx, fy = P(0.5, 0.92)
        d.polygon([(fx, fy - 12 * u), (fx + 5 * u, fy - 3 * u), (fx + 3 * u, fy + 3 * u), (fx - 3 * u, fy + 3 * u), (fx - 5 * u, fy - 3 * u)], fill=255)
        sx, sy = P(0.5, 0.03)
        for k in range(8):
            a = k * math.pi / 4
            d.line([(sx, sy), (sx + math.cos(a) * 5 * u, sy + math.sin(a) * 5 * u)], fill=255, width=max(1, lw - 1))
    elif name == "orbits":
        sx, sy = cx, cy
        d.ellipse([sx - 8 * u, sy - 8 * u, sx + 8 * u, sy + 8 * u], fill=255)
        for k in range(16):
            a = k * math.tau / 16
            d.line([(sx + math.cos(a) * 11 * u, sy + math.sin(a) * 11 * u), (sx + math.cos(a) * 15 * u, sy + math.sin(a) * 15 * u)], fill=255, width=max(1, lw - 1))
        for k, rr in enumerate([22, 31, 40, 48]):
            r = rr * u * min(w, h) / min(w, h)
            d.ellipse([sx - r, sy - r, sx + r, sy + r], outline=255, width=max(1, lw - 1))
            a = rng.random() * math.tau
            px, py = sx + math.cos(a) * r, sy + math.sin(a) * r
            pr = (2.5 + k * 0.8) * u
            d.ellipse([px - pr, py - pr, px + pr, py + pr], fill=255)
            if k == 2:
                d.ellipse([px - 6 * u, py - 6 * u, px + 6 * u, py + 6 * u], outline=255, width=1)
    elif name == "apple":
        ax, ay = P(0.32, 0.36)
        r = 12 * u
        d.ellipse([ax - r - 3 * u, ay - r, ax + 3 * u, ay + r], outline=255, width=lw)
        d.ellipse([ax - 3 * u, ay - r, ax + r + 3 * u, ay + r], outline=255, width=lw)
        d.line([(ax, ay - r), (ax + 2 * u, ay - r - 7 * u)], fill=255, width=lw)
        d.polygon([(ax + 2 * u, ay - r - 5 * u), (ax + 10 * u, ay - r - 10 * u), (ax + 6 * u, ay - r - 3 * u)], fill=255)
        for k in range(3):
            d.line([(ax - 8 * u + k * 8 * u, ay - r - 22 * u), (ax - 8 * u + k * 8 * u, ay - r - 12 * u)], fill=255, width=1)
        ex, ey = P(0.62, 0.72)
        d.ellipse([ex - 34 * u, ey - 14 * u, ex + 34 * u, ey + 14 * u], outline=255, width=max(1, lw - 1))
        d.ellipse([ex - 8 * u, ey - 8 * u, ex + 8 * u, ey + 8 * u], fill=255)
        d.ellipse([ex + 30 * u, ey - 6 * u, ex + 38 * u, ey + 2 * u], fill=255)
        pts = [(x0 + w * (0.12 + 0.5 * t / 20.0), y0 + h * (0.92 - 0.5 * math.sin(math.pi * t / 20.0) * 0.6)) for t in range(21)]
        for i in range(0, 20, 2):
            d.line([pts[i], pts[i + 1]], fill=255, width=1)
    elif name == "tree":
        def branch(x, y, ang, ln, depth):
            ex, ey = x + math.cos(ang) * ln, y + math.sin(ang) * ln
            d.line([(x, y), (ex, ey)], fill=255, width=max(1, lw - (3 - depth) // 2))
            if depth == 0:
                d.ellipse([ex - 2 * u, ey - 2 * u, ex + 2 * u, ey + 2 * u], fill=255)
                return
            for k in range(2 if rng.random() < 0.7 else 3):
                branch(ex, ey, ang + (rng.random() - 0.5) * 1.3, ln * (0.62 + rng.random() * 0.2), depth - 1)
        branch(cx, y1 - h * 0.05, -math.pi / 2, h * 0.28, 4)
        bx, by = P(0.18, 0.16)
        d.ellipse([bx - 8 * u, by - 5 * u, bx + 8 * u, by + 5 * u], fill=255)
        d.ellipse([bx + 4 * u, by - 9 * u, bx + 11 * u, by - 2 * u], fill=255)
        d.polygon([(bx + 11 * u, by - 6 * u), (bx + 16 * u, by - 5 * u), (bx + 11 * u, by - 3 * u)], fill=255)
        d.polygon([(bx - 8 * u, by), (bx - 16 * u, by + 4 * u), (bx - 7 * u, by + 3 * u)], fill=255)
    elif name == "spacetime":
        sig = w * 0.18
        for i in range(9):
            fy = 0.25 + i * 0.07
            pts = []
            for t in range(41):
                x = x0 + w * t / 40.0
                dip = math.exp(-((x - cx) ** 2) / (2 * sig * sig)) * h * 0.16 * (1 - abs(i - 4) / 6.0)
                pts.append((x, y0 + h * fy + dip))
            d.line(pts, fill=255, width=max(1, lw - 1))
        for j in range(11):
            fx = 0.05 + j * 0.09
            pts = []
            for t in range(21):
                y = y0 + h * (0.25 + 0.56 * t / 20.0)
                pull = (cx - (x0 + w * fx)) * 0.25 * math.exp(-((y - (y0 + h * 0.53)) ** 2) / (2 * (h * 0.15) ** 2))
                pts.append((x0 + w * fx + pull, y + math.exp(-((x0 + w * fx - cx) ** 2) / (2 * sig * sig)) * h * 0.1))
            d.line(pts, fill=255, width=max(1, lw - 1))
        r = 9 * u
        d.ellipse([cx - r, y0 + h * 0.5 - r, cx + r, y0 + h * 0.5 + r], fill=255)
        f = font(LATIN, 14 * u)
        t = "E = mc²"
        d.text((cx - f.getlength(t) / 2, y0 + h * 0.86), t, font=f, fill=255)


# ------------------------------------------------------------------ the pictures

def ornament(d, x, y, s):
    d.polygon([(x, y - s), (x + s * 0.6, y), (x, y + s), (x - s * 0.6, y)], fill=255)
    d.ellipse([x - s * 0.25, y - s * 0.25, x + s * 0.25, y + s * 0.25], fill=0)


def hard_front(book, cw, ch, rng):
    W, H = cw * SS, ch * SS
    base = book["cover"]
    img = grained(base, W, H, rng, grain=0.1, mottle=0.18)
    gilt = Image.new("L", (W, H), 0)
    blind = Image.new("L", (W, H), 0)
    g = ImageDraw.Draw(gilt)
    b = ImageDraw.Draw(blind)
    u = W / 100.0
    # (the gilt frame: a double rule, ornaments at the corners; a blind-tooled rule inside it)
    for inset, wd in ((4.5, 0.7), (6.2, 0.35)):
        g.rectangle([inset * u, inset * u, W - inset * u, H - inset * u], outline=255, width=max(1, int(wd * u)))
    b.rectangle([8.5 * u, 8.5 * u, W - 8.5 * u, H - 8.5 * u], outline=255, width=max(1, int(0.5 * u)))
    for (x, y) in [(5.3, 5.3), (100 - 5.3, 5.3), (5.3, H / u - 5.3), (100 - 5.3, H / u - 5.3)]:
        ornament(g, x * u, y * u, 2.6 * u)
    # (the title in gilt, two lines if it's long; the Latin under it; the author at the foot)
    title = book["title"]
    lines = [title] if len(title) <= 6 else [title[:math.ceil(len(title) / 2)], title[math.ceil(len(title) / 2):]]
    ty = H * 0.11
    for line in lines:
        f = text_fit(line, KAI_BOLD, W * 0.74, H * 0.085)
        g.text(((W - f.getlength(line)) / 2, ty), line, font=f, fill=255)
        ty += f.size * 1.12
    if book.get("latin"):
        f = text_fit(book["latin"], LATIN, W * 0.7, H * 0.032)
        g.text(((W - f.getlength(book["latin"])) / 2, ty + H * 0.01), book["latin"], font=f, fill=255)
        ty += f.size * 1.6
    g.line([(W * 0.35, ty + H * 0.012), (W * 0.65, ty + H * 0.012)], fill=255, width=max(1, int(0.4 * u)))
    top = ty + H * 0.04
    motif(g, book["motif"], (W * 0.2, top, W * 0.8, H * 0.84), rng)
    f = text_fit(book["author"], KAI, W * 0.6, H * 0.036)
    g.text(((W - f.getlength(book["author"])) / 2, H * 0.875), book["author"], font=f, fill=255)
    img = put(img, blind, rgb(base, 0.62), 0.9, rng=rng)
    img = put(img, gilt, GILT, 1.0, rough=0.28, rng=rng)
    img = aged(img, rng, 1.0, 0.4)
    return img.resize((cw, ch), Image.LANCZOS)


def hard_spine(book, sw, ch, rng):
    W, H = sw * SS, ch * SS
    base = book["cover"]
    img = grained(base, W, H, rng, grain=0.1, mottle=0.2)
    gilt = Image.new("L", (W, H), 0)
    shade = Image.new("L", (W, H), 0)
    g = ImageDraw.Draw(gilt)
    s = ImageDraw.Draw(shade)
    bands = [0.08, 0.2, 0.56, 0.68, 0.8, 0.92]
    for fy in bands:
        y = H * fy
        s.rectangle([0, y - H * 0.012, W, y + H * 0.012], fill=255)
        g.line([(0, y - H * 0.016), (W, y - H * 0.016)], fill=255, width=max(1, int(H * 0.003)))
        g.line([(0, y + H * 0.016), (W, y + H * 0.016)], fill=255, width=max(1, int(H * 0.003)))
    vertical(g, book["title"], W / 2, H * 0.225, H * 0.535, KAI_BOLD, 255, W * 0.62)
    for fy0, fy1 in ((0.2, 0.08), (0.68, 0.56), (0.8, 0.68), (0.92, 0.8)):
        ornament(g, W / 2, H * (fy0 + fy1) / 2, min(W * 0.18, H * 0.03))
    img = put(img, shade, rgb(base, 1.3), 0.5, rng=rng)
    img = put(img, gilt, GILT, 1.0, rough=0.35, rng=rng)
    img = aged(img, rng, 1.2, 0.5)
    return img.resize((sw, ch), Image.LANCZOS)


def hard_back(book, cw, ch, rng):
    W, H = cw * SS, ch * SS
    img = grained(book["cover"], W, H, rng, grain=0.1, mottle=0.18)
    blind = Image.new("L", (W, H), 0)
    b = ImageDraw.Draw(blind)
    u = W / 100.0
    b.rectangle([5 * u, 5 * u, W - 5 * u, H - 5 * u], outline=255, width=max(1, int(0.6 * u)))
    b.rectangle([7 * u, 7 * u, W - 7 * u, H - 7 * u], outline=255, width=max(1, int(0.3 * u)))
    img = put(img, blind, rgb(book["cover"], 0.6), 0.9, rng=rng)
    img = aged(img, rng, 1.0, 0.4)
    return img.resize((cw, ch), Image.LANCZOS)


def thread_front(book, cw, ch, rng):
    W, H = cw * SS, ch * SS
    base = book["cover"]
    img = grained(base, W, H, rng, grain=0.06, mottle=0.14, fibres=900)
    u = W / 100.0
    # (a print of its motif, faint, on the lower part of the cover)
    ink = Image.new("L", (W, H), 0)
    motif(ImageDraw.Draw(ink), book["motif"], (W * 0.3, H * 0.4, W * 0.84, H * 0.93), rng)
    img = put(img, ink, rgb(book["ink"]), 0.32, rough=0.3, rng=rng)
    # (the title slip on the left: pale paper, a double ink rule round it, the title down it)
    d = ImageDraw.Draw(img)
    sx0, sx1, sy0, sy1 = W * 0.07, W * 0.27, H * 0.05, H * 0.62
    slip = grained((0.9, 0.86, 0.76), int(sx1 - sx0), int(sy1 - sy0), rng, grain=0.05, mottle=0.1, fibres=120)
    img.paste(slip, (int(sx0), int(sy0)))
    d = ImageDraw.Draw(img)
    dark = (40, 30, 22)
    d.rectangle([sx0 + u, sy0 + u, sx1 - u, sy1 - u], outline=dark, width=max(1, int(0.5 * u)))
    d.rectangle([sx0 + 1.9 * u, sy0 + 1.9 * u, sx1 - 1.9 * u, sy1 - 1.9 * u], outline=dark, width=max(1, int(0.2 * u)))
    vertical(d, book["title"], (sx0 + sx1) / 2, sy0 + 5 * u, sy1 - 5 * u, KAI_BOLD, dark, (sx1 - sx0) * 0.62)
    # (a red seal below the slip)
    seal = Image.new("L", (W, H), 0)
    sd = ImageDraw.Draw(seal)
    s0x, s0y, ss = sx0 + 2 * u, sy1 + 3 * u, 9 * u
    sd.rectangle([s0x, s0y, s0x + ss, s0y + ss], outline=255, width=max(1, int(0.9 * u)))
    for k in range(4):
        x = s0x + ss * (0.25 + 0.5 * (k % 2))
        y = s0y + ss * (0.22 + 0.5 * (k // 2))
        sd.line([(x - ss * 0.12, y), (x + ss * 0.12, y), (x, y + ss * 0.18)], fill=255, width=max(1, int(0.7 * u)))
    img = put(img, seal, (168, 40, 28), 0.85, rough=0.35, rng=rng)
    # (the binding on the right: four holes, the thread between them and round the back, round the corners)
    d = ImageDraw.Draw(img)
    hx = W - 6.5 * u
    holes = [H * f for f in (0.1, 0.37, 0.63, 0.9)]
    thread = (222, 214, 192)
    tw = max(2, int(0.7 * u))
    d.line([(hx, holes[0]), (hx, holes[-1])], fill=thread, width=tw)
    for y in holes:
        d.line([(hx, y), (W, y)], fill=thread, width=tw)
    d.line([(hx, holes[0]), (W, holes[0] - 6 * u)], fill=thread, width=tw)
    d.line([(hx, holes[-1]), (W, holes[-1] + 6 * u)], fill=thread, width=tw)
    for y in holes:
        d.ellipse([hx - 0.9 * u, y - 0.9 * u, hx + 0.9 * u, y + 0.9 * u], fill=(30, 24, 18))
    img = aged(img, rng, 1.0, 0.3)
    return img.resize((cw, ch), Image.LANCZOS)


def thread_spine(book, sw, ch, rng):
    W, H = sw * SS, ch * SS
    img = grained(book["cover"], W, H, rng, grain=0.06, mottle=0.14, fibres=200)
    d = ImageDraw.Draw(img)
    thread = (222, 214, 192)
    for f in (0.1, 0.37, 0.63, 0.9):
        d.line([(0, H * f), (W, H * f)], fill=thread, width=max(2, int(H * 0.004)))
    img = aged(img, rng, 0.8, 0.3)
    return img.resize((sw, ch), Image.LANCZOS)


def thread_back(book, cw, ch, rng):
    W, H = cw * SS, ch * SS
    img = grained(book["cover"], W, H, rng, grain=0.06, mottle=0.14, fibres=900)
    d = ImageDraw.Draw(img)
    u = W / 100.0
    hx = 6.5 * u
    thread = (222, 214, 192)
    tw = max(2, int(0.7 * u))
    holes = [H * f for f in (0.1, 0.37, 0.63, 0.9)]
    d.line([(hx, holes[0]), (hx, holes[-1])], fill=thread, width=tw)
    for y in holes:
        d.line([(0, y), (hx, y)], fill=thread, width=tw)
        d.ellipse([hx - 0.9 * u, y - 0.9 * u, hx + 0.9 * u, y + 0.9 * u], fill=(30, 24, 18))
    img = aged(img, rng, 1.0, 0.3)
    return img.resize((cw, ch), Image.LANCZOS)


def pages(w, h, rng, old):
    """The page edges: cream, a fine line between every few leaves, darker where hands have been."""
    a = np.ones((h, w, 3), np.float32) * np.array((0.86, 0.8, 0.66) if old else (0.9, 0.86, 0.76), np.float32)
    lines = rng.random(w).astype(np.float32)
    a *= (0.93 + 0.07 * np.convolve(lines, np.ones(3) / 3, "same"))[None, :, None]
    wave = noise(w, h, rng, 5)
    a *= (0.92 + 0.08 * wave)[..., None]
    img = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))
    return aged(img, rng, 0.8, 0.25)


def marbled(w, h, rng, base):
    """The hardcover's endpaper: marbled in two colours and cream."""
    n1 = noise(w, h, rng, 3, 3)
    n2 = noise(w, h, rng, 6, 2)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    v = np.sin((xx / w * 9.0 + n1 * 6.0 + n2 * 2.0) * math.pi)
    c1 = np.array(base, np.float32)
    c2 = np.array((0.85, 0.8, 0.68), np.float32)
    c3 = np.array([min(1, base[0] * 1.6), min(1, base[1] * 1.4), min(1, base[2] * 1.2)], np.float32)
    t = (v[..., None] + 1) / 2
    col = c1 * (1 - t) + c2 * t
    col = np.where((v > 0.85)[..., None], c3, col)
    return Image.fromarray(np.clip(col * 255, 0, 255).astype(np.uint8))


def atlas(book, size):
    """The book's one picture: front, back strip, back on top; page edges, inner paper, board edge below.
    Returns it and each part's rectangle (px)."""
    W, H, T = size
    # (each book its own dice, the same every run)
    rng = np.random.default_rng(sum(ord(c) * 131 ** i for i, c in enumerate(book["id"])) % (2 ** 31))
    a, t = W / H, T / H
    ch = int(min(700, (ATLAS - 16) / (2 * a + t)))
    cw = int(ch * a)
    sw = max(28, int(ch * t))
    hard = book["bind"] == "hard"
    img = Image.new("RGB", (ATLAS, ATLAS), (40, 30, 24))
    front = (hard_front if hard else thread_front)(book, cw, ch, rng)
    spine = (hard_spine if hard else thread_spine)(book, sw, ch, rng)
    back = (hard_back if hard else thread_back)(book, cw, ch, rng)
    rect = {"front": (0, 0, cw, ch), "spine": (cw + 4, 0, sw, ch), "back": (cw + sw + 8, 0, cw, ch)}
    img.paste(front, rect["front"][:2])
    img.paste(spine, rect["spine"][:2])
    img.paste(back, rect["back"][:2])
    yb = ch + 8
    hb = ATLAS - yb - 4
    rect["pages"] = (0, yb, 640, hb)
    img.paste(pages(640, hb, rng, hard), rect["pages"][:2])
    rect["inner"] = (648, yb, ATLAS - 648 - 72, hb)
    inner = marbled(rect["inner"][2], hb, rng, book["cover"]) if hard else grained((0.88, 0.84, 0.74), rect["inner"][2], hb, rng, 0.05, 0.1)
    img.paste(inner, rect["inner"][:2])
    rect["edge"] = (ATLAS - 68, yb, 64, 64)
    img.paste(Image.new("RGB", (64, 64), rgb(book["cover"], 0.8)), rect["edge"][:2])
    return img, front, rect


# ------------------------------------------------------------------ the shapes

def load_sets():
    bpy.ops.wm.open_mainfile(filepath=ARGS["hard"])
    hard = {}
    for name in HARD_SHAPES:
        o = bpy.data.objects[name]
        hard[name] = [(v.co.x, v.co.y, v.co.z) for v in o.data.vertices], [list(p.vertices) for p in o.data.polygons]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=ARGS["thread"])
    o = bpy.data.objects["Book_s"]
    thread = [(v.co.x, v.co.y, v.co.z) for v in o.data.vertices], [list(p.vertices) for p in o.data.polygons]
    return hard, thread


def shaped(book, i, hard_sets, thread_set, rng):
    """The book's own vertices and faces (m, lying front up, its spine on +x if bound on the right, -x
    if on the left, its top toward +y) and its size."""
    j = 1.0 + (rng.random() - 0.5) * 2 * SIZE_JITTER
    if book["bind"] == "thread":
        verts, faces = thread_set
        v = np.array(verts, np.float64)
        v -= (v.max(0) + v.min(0)) / 2
        # (its pages: what's between the boards; its boards cut back to them, its rounded back flattened)
        lo, hi = v[:, 2].min(), v[:, 2].max()
        board = (hi - lo) * 0.14
        inner = v[(v[:, 2] > lo + board) & (v[:, 2] < hi - board)]
        px0, px1 = inner[:, 0].min(), inner[:, 0].max()
        py0, py1 = inner[:, 1].min(), inner[:, 1].max()
        v[:, 0] = np.clip(v[:, 0], px0, px1)
        v[:, 1] = np.clip(v[:, 1], py0, py1)
        # (mirrored so its back is on +x: bound on the right)
        v[:, 0] *= -1
        faces = [list(reversed(f)) for f in faces]
        size = np.array(THREAD) * np.array([j, j, 1.0 + (rng.random() - 0.5) * 0.3])
    else:
        name = HARD_SHAPES[i % len(HARD_SHAPES)]
        verts, faces = hard_sets[name]
        v = np.array(verts, np.float64)
        v -= (v.max(0) + v.min(0)) / 2
        # (turned over so its front is up, its back on -x: bound on the left)
        v[:, 0] *= -1
        v[:, 2] *= -1
        ext = v.max(0) - v.min(0)
        high = HARD_HIGH[0] + rng.random() * (HARD_HIGH[1] - HARD_HIGH[0])
        # (most of the set are squat, near square; a book's width is two thirds to three quarters its height)
        aspect = min(HARD_ASPECT[1], max(HARD_ASPECT[0], ext[0] / ext[1]))
        size = np.array([aspect * high, high, min(HARD_THICK, ext[2] / ext[1] * high)])
        # (its corners worn a little rounder)
        half = (v.max(0) - v.min(0)) / 2
        corner = (np.abs(v[:, 0]) > half[0] * 0.97) & (np.abs(v[:, 1]) > half[1] * 0.97)
        wear = np.random.default_rng(rng.randrange(1 << 30))
        v[corner, 0] *= 1.0 - wear.random(int(corner.sum())) * 0.012
        v[corner, 1] *= 1.0 - wear.random(int(corner.sum())) * 0.012
    ext = v.max(0) - v.min(0)
    v = v / ext * size
    # (lying on the ground: its underside at 0)
    v[:, 2] -= v[:, 2].min()
    return v, faces, size


def build(book, v, faces, size, rect, img_path):
    me = bpy.data.meshes.new("book_" + book["id"])
    me.from_pydata([tuple(p) for p in v], [], faces)
    me.update()
    obj = bpy.data.objects.new("book_" + book["id"], me)
    bpy.context.scene.collection.objects.link(obj)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uvl = bm.loops.layers.uv.verify()
    lo = v.min(0)
    hi = v.max(0)
    ext = hi - lo
    spine = 1.0 if book["bind"] == "thread" else -1.0
    board = ext[2] * 0.16

    def at(r, s, t):
        x, y, w, h = r
        return ((x + s * w) / ATLAS, 1.0 - (y + t * h) / ATLAS)

    for f in bm.faces:
        n = f.normal
        c = f.calc_center_median()
        ax = max(range(3), key=lambda k: abs(n[k]))
        for loop in f.loops:
            p = loop.vert.co
            s = (p.x - lo[0]) / ext[0]
            t = 1.0 - (p.y - lo[1]) / ext[1]
            q = (p.z - lo[2]) / ext[2]
            if ax == 2 and (c.z > hi[2] - board or c.z < lo[2] + board):
                if n.z > 0:
                    uv = at(rect["front"], s, t)
                else:
                    uv = at(rect["back"], 1.0 - s, t)
            elif ax == 2:
                uv = at(rect["inner"], s, t)
            elif ax == 0 and (n.x > 0) == (spine > 0):
                uv = at(rect["spine"], (1.0 - q) if spine > 0 else q, t)
            elif c.z > hi[2] - board * 0.5 or c.z < lo[2] + board * 0.5:
                uv = at(rect["edge"], 0.5, 0.5)
            else:
                other = t if ax == 0 else s
                uv = at(rect["pages"], q, other)
            loop[uvl].uv = uv
    bm.to_mesh(me)
    bm.free()
    mat = bpy.data.materials.new("book_" + book["id"])
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(img_path)
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.62 if book["bind"] == "hard" else 0.85
    me.materials.append(mat)
    return obj


def main():
    out = ARGS["out"]
    covers = ARGS["covers"]
    os.makedirs(out, exist_ok=True)
    os.makedirs(covers, exist_ok=True)
    hard_sets, thread_set = load_sets()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    tmp = os.path.join(out, ".atlas")
    os.makedirs(tmp, exist_ok=True)
    sizes = {}
    sheet = []
    hard_i = 0
    for book in BOOKS:
        rng = random.Random(book["id"])
        v, faces, size = shaped(book, hard_i, hard_sets, thread_set, rng)
        if book["bind"] == "hard":
            hard_i += 1
        img, front, rect = atlas(book, size)
        path = os.path.join(tmp, book["id"] + ".png")
        img.save(path)
        obj = build(book, v, faces, size, rect, path)
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        glb = os.path.join(out, "book_%s.glb" % book["id"])
        bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_apply=True,
                                  export_texcoords=True, export_normals=True, export_materials="EXPORT",
                                  export_image_format="JPEG", export_jpeg_quality=86)
        bpy.data.objects.remove(obj)
        k = COVER_PX / front.width
        front.resize((COVER_PX, int(front.height * k)), Image.LANCZOS).save(os.path.join(covers, book["id"] + ".jpg"), quality=88)
        sizes["book_" + book["id"]] = {"size": [round(float(s), 3) for s in size], "bind": book["bind"]}
        sheet.append(front)
        print("WROTE", book["id"], [round(float(s), 3) for s in size], os.path.getsize(glb))
    json.dump(sizes, open(os.path.join(out, "books.json"), "w"), indent=1, sort_keys=True)
    for f in os.listdir(tmp):
        os.remove(os.path.join(tmp, f))
    os.rmdir(tmp)
    if "sheet" in ARGS:
        cols = 6
        cw = 200
        rows = math.ceil(len(sheet) / cols)
        board = Image.new("RGB", (cols * (cw + 12) + 12, rows * 300 + 12), (24, 22, 20))
        for i, f in enumerate(sheet):
            k = cw / f.width
            im = f.resize((cw, int(f.height * k)), Image.LANCZOS)
            board.paste(im, (12 + (i % cols) * (cw + 12), 12 + (i // cols) * 300))
        board.save(ARGS["sheet"])


main()
