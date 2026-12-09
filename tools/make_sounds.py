"""Synthesize the game's sound effects, ambience loops and music.

User request: sound, from scratch - there were no audio assets at all.
Everything here is generated (numpy only): filtered noise, pitched sweeps,
additive bells, granular crunches, a few hand-built drones. Mono, 22.05
kHz, 16-bit WAV; Godot imports them compressed (QOA). Loops are made
seamless by crossfading their tail into their head.

  python tools/make_sounds.py [--only a,b] [OUT_DIR=assets/audio]
"""
import math
import os
import sys
import wave
import zlib

import numpy as np

SR = 22050
RNG = np.random.default_rng(7)


# --- building blocks -----------------------------------------------------------

def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def white(dur):
    return RNG.uniform(-1.0, 1.0, int(dur * SR))


def spectral(x, response):
    """Filter by a frequency response: response(freqs_hz) -> gain."""
    n = len(x)
    f = np.fft.rfftfreq(n, 1.0 / SR)
    return np.fft.irfft(np.fft.rfft(x) * response(f), n)


def lowpass(x, cutoff, order=2):
    return spectral(x, lambda f: 1.0 / np.sqrt(1.0 + (f / cutoff) ** (2 * order)))


def highpass(x, cutoff, order=2):
    return spectral(x, lambda f: 1.0 / np.sqrt(1.0 + (cutoff / np.maximum(f, 1e-3)) ** (2 * order)))


def bandpass(x, center, width):
    return spectral(x, lambda f: np.exp(-0.5 * ((f - center) / width) ** 2))


def pink(dur):
    return spectral(white(dur), lambda f: 1.0 / np.sqrt(np.maximum(f, 20.0))) * 8.0


def sweep_filter(x, centers, width_ratio=0.35, block=1024):
    """Time-varying band-pass: centers(t in 0..1) -> Hz, overlap-added blocks."""
    n = len(x)
    hop = block // 2
    win = np.hanning(block)
    out = np.zeros(n + block)
    pad = np.concatenate([x, np.zeros(block)])
    f = np.fft.rfftfreq(block, 1.0 / SR)
    for start in range(0, n, hop):
        c = centers(min(start / max(n - 1, 1), 1.0))
        resp = np.exp(-0.5 * ((f - c) / (c * width_ratio)) ** 2)
        seg = pad[start:start + block] * win
        out[start:start + block] += np.fft.irfft(np.fft.rfft(seg) * resp, block)
    return out[:n]


def env_ad(n, attack, decay_tau, sustain_end=None):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    d = np.exp(-np.maximum(t - attack, 0) / decay_tau)
    return a * d


def tone(freq, dur, phase=0.0):
    """Sine with a frequency that may be an array (glide)."""
    n = int(dur * SR)
    if np.isscalar(freq):
        freq = np.full(n, float(freq))
    return np.sin(2 * np.pi * np.cumsum(freq) / SR + phase)


def glide(f0, f1, dur, curve=1.0):
    t = np.linspace(0, 1, int(dur * SR)) ** curve
    return f0 * (f1 / f0) ** t


def bell(freq, dur, partials=((1, 1.0), (2.76, 0.45), (5.4, 0.25), (8.9, 0.12)), tau=0.6):
    n = int(dur * SR)
    out = np.zeros(n)
    for ratio, amp in partials:
        out += amp * tone(freq * ratio, dur) * env_ad(n, 0.002, tau / math.sqrt(ratio))
    return out


def place(dst, src, at):
    i = int(at * SR)
    j = min(len(dst), i + len(src))
    if i < len(dst):
        dst[i:j] += src[:j - i]
    return dst


def reverb(x, room=0.35, tail=1.2, wet=0.25):
    """Cheap diffuse tail: the signal convolved with decaying noise."""
    n = int(tail * SR)
    ir = white(tail) * np.exp(-np.arange(n) / (SR * tail * room))
    ir = lowpass(ir, 5000)
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    y = np.convolve(x, ir)
    y = np.concatenate([y, np.zeros(len(x) + n - len(y))])
    dry = np.concatenate([x, np.zeros(n)])
    return dry * (1 - wet) + y * wet


def fade(x, fin=0.005, fout=0.02):
    n = len(x)
    a, b = int(fin * SR), int(fout * SR)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[-b:] *= np.linspace(1, 0, b)
    return x


def loopify(x, xfade=0.5):
    """Seamless loop: the tail is crossfaded into the head and dropped."""
    k = int(xfade * SR)
    head, body, tail = x[:k], x[k:-k], x[-k:]
    ramp = np.linspace(0, 1, k)
    mixed = tail * (1 - ramp) + head * ramp
    return np.concatenate([mixed, body])


def norm(x, peak=0.9):
    m = np.max(np.abs(x)) + 1e-9
    return x / m * peak


def crunch(n_grains, dur, band=(1500, 5000), grain=0.012, level=1.0):
    out = np.zeros(int(dur * SR))
    for _ in range(n_grains):
        g = white(grain) * np.exp(-np.linspace(0, 5, int(grain * SR)))
        g = bandpass(g, RNG.uniform(*band), 900)
        place(out, g * RNG.uniform(0.3, 1.0) * level, RNG.uniform(0, dur - grain))
    return out


# --- effects -------------------------------------------------------------------

def cast():
    d = 0.42
    x = sweep_filter(white(d), lambda u: 500 + 2600 * math.sin(math.pi * u) ** 1.5, 0.5)
    x *= np.sin(np.linspace(0, math.pi, len(x))) ** 1.2
    return norm(x, 0.7)


def plop():
    d = 0.35
    n = int(d * SR)
    body = tone(glide(700, 180, d, 0.4), d) * env_ad(n, 0.001, 0.05)
    splash = lowpass(white(d), 2500) * env_ad(n, 0.001, 0.035) * 0.6
    bub = np.zeros(n)
    for k in range(4):
        b = 0.08
        place(bub, tone(glide(RNG.uniform(900, 1400), RNG.uniform(1500, 2200), b), b) * env_ad(int(b * SR), 0.001, 0.02) * 0.25,
              0.06 + k * 0.045)
    return norm(fade(body + splash + bub), 0.75)


def nibble():
    d = 0.18
    n = int(d * SR)
    x = tone(glide(900, 500, d), d) * env_ad(n, 0.001, 0.03) * 0.6 + lowpass(white(d), 1800) * env_ad(n, 0.001, 0.02) * 0.4
    return norm(fade(x), 0.45)


def splash(size=1.0):
    d = 0.5 + 0.4 * size
    n = int(d * SR)
    x = sweep_filter(white(d), lambda u: 3200 * (1 - 0.7 * u) + 300, 0.9) * env_ad(n, 0.004, 0.12 + 0.15 * size)
    drops = np.zeros(n)
    for _ in range(int(10 * size) + 6):
        b = 0.05
        place(drops, tone(glide(RNG.uniform(800, 2000), RNG.uniform(1800, 3200), b), b) * env_ad(int(b * SR), 0.001, 0.012)
              * RNG.uniform(0.1, 0.35), RNG.uniform(0.05, d - 0.06))
    low = lowpass(white(d), 300) * env_ad(n, 0.002, 0.08) * size
    return norm(fade(x + drops + low * 0.8), 0.85)


def reel_loop():
    d = 1.0
    x = np.zeros(int(d * SR))
    rate = 28
    for k in range(int(d * rate)):
        c = bandpass(white(0.006), RNG.uniform(3000, 4200), 800) * np.exp(-np.linspace(0, 6, int(0.006 * SR)))
        place(x, c * RNG.uniform(0.7, 1.0), k / rate)
    hum = bandpass(white(d), 600, 150) * 0.12
    return norm(loopify(np.concatenate([x + hum, (x + hum)[:int(0.05 * SR)]]), 0.05), 0.5)


def creak_loop():
    d = 1.6
    t = t_axis(d)
    x = bandpass(white(d), 900, 60) * (0.5 + 0.5 * np.sin(2 * np.pi * 3.1 * t) ** 2)
    x += bandpass(white(d), 1500, 40) * 0.5 * (0.5 + 0.5 * np.sin(2 * np.pi * 2.3 * t + 1))
    grit = crunch(40, d, (800, 2000), 0.02, 0.4)
    return norm(loopify(x + grit, 0.3), 0.45)


def snap():
    d = 0.5
    n = int(d * SR)
    twang = sum(tone(1700 * r, d) * env_ad(n, 0.0005, 0.08 / r) / r for r in (1, 2.01, 3.03))
    crack = highpass(white(d), 2000) * env_ad(n, 0.0005, 0.01)
    return norm(fade(reverb(twang * 0.6 + crack, 0.2, 0.6, 0.2)), 0.8)


def chime(notes=(660, 880, 990), gap=0.09, tau=0.5):
    d = gap * len(notes) + 1.0
    x = np.zeros(int(d * SR))
    for i, f in enumerate(notes):
        place(x, bell(f, 1.0, tau=tau), i * gap)
    return norm(fade(reverb(x, 0.3, 0.8, 0.2)), 0.6)


def perfect():
    return chime((880, 1175, 1568), 0.06, 0.4)


def catch_ok():
    return chime((523, 659, 784, 1046), 0.08, 0.6)


def fail():
    d = 0.6
    n = int(d * SR)
    x = tone(glide(330, 220, d), d) * env_ad(n, 0.01, 0.25) + tone(glide(262, 175, d), d) * env_ad(n, 0.01, 0.25) * 0.6
    return norm(fade(lowpass(x, 1200)), 0.4)


def ignite():
    d = 0.8
    n = int(d * SR)
    whoosh = sweep_filter(white(d), lambda u: 400 + 1800 * u, 0.6) * env_ad(n, 0.12, 0.25)
    crackle = crunch(30, d, (2000, 6000), 0.006, 0.6) * np.linspace(1, 0.3, n)
    return norm(fade(whoosh + crackle), 0.55)


def extinguish():
    d = 0.4
    n = int(d * SR)
    x = sweep_filter(white(d), lambda u: 1500 - 1100 * u, 0.6) * env_ad(n, 0.01, 0.12)
    return norm(fade(x), 0.4)


def flash():
    d = 0.9
    n = int(d * SR)
    zap = tone(glide(400, 2400, 0.25), 0.25)
    zap = np.concatenate([zap, np.zeros(n - len(zap))]) * env_ad(n, 0.005, 0.12)
    shimmer = sum(tone(f, d) * 0.2 for f in (2093, 2637, 3136)) * env_ad(n, 0.02, 0.3)
    burst = highpass(white(d), 1500) * env_ad(n, 0.001, 0.06)
    return norm(fade(reverb(zap * 0.6 + shimmer + burst * 0.7, 0.3, 1.0, 0.3)), 0.75)


def step(kind):
    if kind == "wood":
        d = 0.14
        n = int(d * SR)
        x = tone(glide(210, 150, d), d) * env_ad(n, 0.001, 0.03) + bandpass(white(d), 900, 300) * env_ad(n, 0.001, 0.01)
        return norm(fade(x), 0.35)
    if kind == "snow":
        return norm(fade(lowpass(crunch(35, 0.16, (900, 3500), 0.01), 5000)), 0.35)
    d = 0.1
    n = int(d * SR)
    x = lowpass(white(d), 900 if kind == "soft" else 1600) * env_ad(n, 0.004, 0.025)
    return norm(fade(x), 0.3)


def chain_loop():
    d = 2.4
    x = np.zeros(int(d * SR))
    t = 0.05
    while t < d - 0.2:
        f = RNG.uniform(1800, 3400)
        c = bell(f, 0.25, ((1, 1.0), (2.2, 0.6), (3.7, 0.4), (5.9, 0.3)), 0.06)
        place(x, c * RNG.uniform(0.3, 0.9), t)
        t += RNG.uniform(0.05, 0.22) if RNG.random() < 0.7 else RNG.uniform(0.3, 0.5)
    drag = bandpass(white(d), 1200, 500) * 0.15 * (0.6 + 0.4 * np.sin(2 * np.pi * 0.8 * t_axis(d)))
    return norm(loopify(x + drag, 0.25), 0.5)


def whisper():
    d = 1.8
    t = t_axis(d)
    breath = sum(bandpass(white(d), f, bw) * a for f, bw, a in ((700, 120, 1.0), (1200, 150, 0.7), (2600, 300, 0.5)))
    am = np.clip(np.sin(2 * np.pi * 2.2 * t) * 0.5 + np.sin(2 * np.pi * 5.3 * t) * 0.3 + 0.35, 0, 1) ** 2
    x = breath * am * np.sin(np.linspace(0, math.pi, len(t)))
    return norm(fade(reverb(x, 0.5, 1.5, 0.45)), 0.5)


def moan():
    d = 2.6
    n = int(d * SR)
    f = glide(160, 110, d, 0.7) * (1 + 0.02 * np.sin(2 * np.pi * 5 * t_axis(d)))
    x = sum(tone(f * k, d) / k for k in (1, 2, 3)) * env_ad(n, 0.4, 1.2)
    x += bandpass(white(d), 500, 150) * env_ad(n, 0.3, 1.0) * 0.4
    return norm(fade(reverb(lowpass(x, 1400), 0.6, 2.0, 0.5)), 0.55)


def emerge():
    d = 1.6
    n = int(d * SR)
    gurgle = np.zeros(n)
    for _ in range(30):
        b = RNG.uniform(0.04, 0.12)
        f0 = RNG.uniform(150, 400)
        place(gurgle, tone(glide(f0, f0 * 2.2, b), b) * env_ad(int(b * SR), 0.005, b / 3) * RNG.uniform(0.2, 0.6),
              RNG.uniform(0, 0.9))
    big = splash(1.4)
    out = place(gurgle, big * 0.9, 0.7)
    return norm(fade(out + np.concatenate([moan()[:n] * 0.25, np.zeros(max(0, n - len(moan())))])[:n]), 0.8)


def cage():
    d = 0.8
    x = np.zeros(int(d * SR))
    for k in range(4):
        place(x, bell(RNG.uniform(300, 520), 0.5, ((1, 1.0), (2.4, 0.7), (4.1, 0.5), (6.6, 0.3)), 0.12) * RNG.uniform(0.6, 1.0),
              k * RNG.uniform(0.08, 0.14))
    return norm(fade(reverb(x, 0.3, 0.8, 0.25)), 0.65)


def heartbeat_loop():
    d = 0.85
    n = int(d * SR)
    x = np.zeros(n)
    for at, amp in ((0.0, 1.0), (0.22, 0.7)):
        b = 0.18
        th = tone(glide(70, 45, b), b) * env_ad(int(b * SR), 0.004, 0.05) * amp
        place(x, th, at)
    return norm(lowpass(x, 300), 0.8)


def offering():
    d = 2.2
    x = bell(196, d, ((1, 1.0), (2.0, 0.5), (2.76, 0.4), (5.4, 0.2)), 1.2) + bell(294, d, tau=1.0) * 0.4
    return norm(fade(reverb(x, 0.6, 1.8, 0.4)), 0.6)


def rock_flip():
    d = 0.5
    n = int(d * SR)
    scrape = bandpass(white(d), 1200, 500) * env_ad(n, 0.05, 0.12)
    thud = tone(glide(120, 60, 0.2), 0.2) * env_ad(int(0.2 * SR), 0.002, 0.05)
    x = place(scrape * 0.6, thud, 0.2)
    return norm(fade(x), 0.55)


def chop():
    """User request (chopping trees): an axe biting into a trunk - a dull
    woody knock with a short crack on top."""
    d = 0.45
    n = int(d * SR)
    knock = lowpass(white(d), 700) * env_ad(n, 0.001, 0.05)
    body = tone(glide(210, 150, d), d) * env_ad(n, 0.001, 0.07)
    crack = bandpass(white(0.05), 3200, 1500) * env_ad(int(0.05 * SR), 0.0005, 0.008)
    x = knock * 0.8 + body * 0.5
    place(x, crack * 0.5, 0.0)
    return norm(fade(reverb(x, 0.3, 0.5, 0.15)), 0.6)


def gunshot():
    """User request (the pistol): a shot - a hard crack, a low boom and its
    echo off the trees."""
    d = 1.4
    n = int(d * SR)
    crack = highpass(white(d), 1500) * env_ad(n, 0.0002, 0.012)
    boom = lowpass(white(d), 260) * env_ad(n, 0.001, 0.09) * 2.0
    thump = tone(glide(110, 45, d, 0.3), d) * env_ad(n, 0.001, 0.06)
    x = crack * 0.9 + boom + thump * 0.8
    return norm(fade(reverb(x, 0.7, 1.2, 0.35)), 0.85)


def tap():
    d = 0.05
    n = int(d * SR)
    return norm(fade(bandpass(white(d), 2500, 900) * env_ad(n, 0.0005, 0.008)), 0.3)


def whoosh_hit():
    d = 0.45
    n = int(d * SR)
    w = sweep_filter(white(d), lambda u: 800 + 3000 * u, 0.5) * np.linspace(0.2, 1, n) ** 2
    hit = lowpass(white(0.12), 900) * env_ad(int(0.12 * SR), 0.001, 0.03)
    return norm(fade(place(w * 0.7, hit + bell(1320, 0.12, tau=0.08)[:len(hit)] * 0.3, 0.3)), 0.7)


def flop():
    d = 0.7
    x = np.zeros(int(d * SR))
    for k in range(3):
        s = lowpass(white(0.07), 1500) * env_ad(int(0.07 * SR), 0.001, 0.015)
        place(x, s * (1 - k * 0.25), k * 0.18 + RNG.uniform(0, 0.04))
    return norm(fade(x), 0.5)


def thunder():
    d = 4.0
    n = int(d * SR)
    crack = highpass(white(d), 800) * env_ad(n, 0.003, 0.08)
    rumble = lowpass(pink(d), 180) * env_ad(n, 0.15, 1.2) * (1 + 0.5 * np.sin(2 * np.pi * 1.3 * t_axis(d)))
    return norm(fade(crack * 0.4 + rumble, 0.01, 0.5), 0.9)


def dragon_roar():
    """User request: the night falls and the dragon comes - its roar, heard all over the map. A
    big throat: a low voice gliding up then down (rough with fast wobble), a rasp of breath over
    it, formants of a wide-open maw, a ground rumble under it, and the far woods' echo."""
    d = 3.4
    n = int(d * SR)
    t = t_axis(d)
    rise = np.minimum(t / 0.5, 1.0)
    f = 70 + 75 * np.sin(np.pi * np.clip(t / 2.6, 0, 1)) ** 0.7 * rise
    f = f * (1 + 0.035 * np.sin(2 * np.pi * 23 * t) + 0.02 * RNG.standard_normal(n).cumsum() / np.sqrt(n))
    phase = 2 * np.pi * np.cumsum(f) / SR
    voice = sum(np.sin(phase * k + RNG.uniform(0, 6)) / k ** 0.9 for k in range(1, 14))
    # (a rough, growling throat: the voice gated by its own fast flutter)
    voice *= 0.65 + 0.35 * np.sign(np.sin(2 * np.pi * 31 * t)) * np.abs(np.sin(2 * np.pi * 31 * t)) ** 0.3
    shape = env_ad(n, 0.25, 1.6) * np.clip((2.9 - t) / 0.7, 0, 1)
    maw = sum(bandpass(voice, fc, bw) * g for fc, bw, g in ((300, 160, 1.0), (750, 260, 0.8), (1700, 500, 0.45), (2900, 700, 0.2)))
    rasp = sum(bandpass(white(d), fc, bw) * g for fc, bw, g in ((900, 400, 0.6), (2200, 900, 0.4), (4200, 1500, 0.2)))
    rasp *= (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 31 * t))) * shape
    rumble = lowpass(pink(d), 120) * env_ad(n, 0.2, 2.0) * 0.9
    x = (maw * 0.9 + lowpass(voice, 260) * 0.5) * shape + rasp * 0.5 + rumble
    return norm(fade(reverb(x, 0.85, 2.6, 0.5), 0.01, 0.6), 0.95)


def dragon_growl():
    """User request (the dragon's words as it walks the map before the night): under each line a
    low throaty growl - short, quiet, close: the roar's voice without its rise, a breath of rasp,
    no echo of the woods."""
    d = 1.3
    n = int(d * SR)
    t = t_axis(d)
    f = 58 + 10 * np.sin(np.pi * np.clip(t / d, 0, 1))
    f = f * (1 + 0.04 * np.sin(2 * np.pi * 19 * t) + 0.02 * RNG.standard_normal(n).cumsum() / np.sqrt(n))
    phase = 2 * np.pi * np.cumsum(f) / SR
    voice = sum(np.sin(phase * k + RNG.uniform(0, 6)) / k ** 1.1 for k in range(1, 12))
    voice *= 0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 27 * t)) ** 0.4
    shape = env_ad(n, 0.18, 0.7)
    throat = sum(bandpass(voice, fc, bw) * g for fc, bw, g in ((220, 120, 1.0), (520, 220, 0.6), (1300, 400, 0.25)))
    rasp = bandpass(white(d), 1100, 600) * (0.5 + 0.5 * np.abs(np.sin(2 * np.pi * 27 * t))) * 0.35
    x = (throat + lowpass(voice, 200) * 0.6 + rasp) * shape
    return norm(fade(reverb(x, 0.3, 0.6, 0.2), 0.01, 0.3), 0.6)


def caw():
    """User request (12/9: "現實中烏鴉很愛叫，我們就把它設計成很聒噪的角色"): the crow's caw under each thing it says
    (Raven) - two harsh, nasal "kaaw"s: a buzzy voice (a stack of harmonics near 560 Hz, roughened by a fast flutter,
    a breath of rasp over it) through a crow's throat (formants near 650 Hz, 1.1 and 2.4 kHz), each lifting a little
    and dropping at its end, the second lower and longer."""
    d = 1.0
    x = np.zeros(int(d * SR))
    for at, f0, length, gain in ((0.0, 560, 0.30, 1.0), (0.40, 515, 0.36, 0.85)):
        n = int(length * SR)
        t = np.arange(n) / SR
        u = t / length
        f = f0 * (1 + 0.08 * np.sin(np.pi * np.clip(u / 0.6, 0, 1)) - 0.18 * np.clip((u - 0.6) / 0.4, 0, 1) ** 2)
        f = f * (1 + 0.015 * np.sin(2 * np.pi * 31 * t) + 0.01 * RNG.standard_normal(n).cumsum() / np.sqrt(n))
        phase = 2 * np.pi * np.cumsum(f) / SR
        voice = sum(np.sin(phase * k + RNG.uniform(0, 6)) / k ** 0.7 for k in range(1, 18) if k * f0 * 1.1 < SR / 2 - 500)
        voice = voice * (1 + 0.5 * np.sin(2 * np.pi * 90 * t + RNG.uniform(0, 6)))
        throat = bandpass(voice, 1100, 380) + bandpass(voice, 2400, 600) * 0.7 + bandpass(voice, 650, 200) * 0.4
        rasp = bandpass(RNG.uniform(-1.0, 1.0, n), 1800, 1200) * np.std(throat) * 1.2
        shape = np.clip(u / 0.06, 0, 1) * (1 - np.clip((u - 0.7) / 0.3, 0, 1)) ** 1.5
        place(x, (throat + rasp) * shape * gain, at)
    return norm(fade(reverb(x, 0.3, 0.6, 0.15)), 0.7)


def escape_sparkle():
    d = 1.6
    x = np.zeros(int(d * SR))
    for k in range(10):
        place(x, bell(RNG.choice([1046, 1318, 1568, 2093, 2637]), 0.8, tau=0.3) * 0.5, k * 0.07)
    return norm(fade(reverb(x, 0.4, 1.2, 0.35)), 0.55)


# --- the menus (user request: the MMO look - and its sound) --------------------

def flutter():
    """User request (small birds flying up out of the trees and bushes): a handful of birds taking
    off - each a quick run of soft wingbeats (filtered noise pulsed ~16-22 times a second), fading as
    it climbs away, the birds a few hundredths of a second apart."""
    d = 1.1
    n = int(d * SR)
    x = np.zeros(n)
    for b in range(4):
        rate = RNG.uniform(15.0, 22.0)
        start = RNG.uniform(0.0, 0.18)
        k = int((d - start) * SR)
        t = np.arange(k) / SR
        beats = np.clip(np.sin(2 * np.pi * rate * t + RNG.uniform(0, 6.28)), 0, 1) ** 3
        wing = bandpass(white(d - start), RNG.uniform(1100, 1700), 1400)[:k] * beats
        wing *= np.exp(-t / RNG.uniform(0.25, 0.4)) * (1.0 - np.exp(-t / 0.01))
        place(x, wing * RNG.uniform(0.6, 1.0), start)
    return norm(fade(x), 0.5)


def ui_click():
    """A button: a soft wooden tock with a little click on top."""
    d = 0.09
    n = int(d * SR)
    click = bandpass(white(d), 1900, 800) * env_ad(n, 0.0005, 0.005)
    body = tone(glide(430, 300, d), d) * env_ad(n, 0.001, 0.018)
    return norm(fade(click * 0.6 + body * 0.7), 0.35)


def ui_open():
    """A page opening: a leathery swish rising, a knock under it."""
    d = 0.42
    swish = sweep_filter(pink(d), lambda u: 450 + 1900 * u ** 1.3, 0.5, 512)
    swish *= np.sin(np.linspace(0, math.pi, len(swish))) ** 1.5
    x = swish * 0.8
    place(x, tone(glide(170, 90, 0.16), 0.16) * env_ad(int(0.16 * SR), 0.002, 0.04) * 0.7, 0.0)
    return norm(fade(x), 0.4)


def ui_close():
    """A page closing: the swish falling, the knock at the end."""
    d = 0.32
    swish = sweep_filter(pink(d), lambda u: 2000 - 1500 * u ** 0.8, 0.5, 512)
    swish *= np.sin(np.linspace(0, math.pi, len(swish))) ** 1.5
    x = swish * 0.7
    place(x, tone(glide(150, 85, 0.14), 0.14) * env_ad(int(0.14 * SR), 0.002, 0.035) * 0.6, d - 0.16)
    return norm(fade(x), 0.35)


def coins():
    """Buying or selling: a handful of coins clinking down."""
    d = 0.75
    x = np.zeros(int(d * SR))
    at = 0.0
    for _ in range(5):
        f = RNG.uniform(2500, 4300)
        c = bell(f, 0.35, partials=((1, 1.0), (2.13, 0.5), (3.87, 0.3), (5.7, 0.15)), tau=RNG.uniform(0.08, 0.16))
        tick = bandpass(white(0.01), 6000, 3000) * np.hanning(int(0.01 * SR)) * 0.5
        place(x, c * RNG.uniform(0.5, 1.0), at)
        place(x, tick, at)
        at += RNG.uniform(0.04, 0.09)
    return norm(fade(reverb(x, 0.3, 0.6, 0.2)[:len(x)]), 0.45)


# --- ambience (loops) ----------------------------------------------------------

def crickets(d, density=1.0, pitch=4300):
    x = np.zeros(int(d * SR))
    voices = int(5 * density)
    for v in range(voices):
        f = pitch * RNG.uniform(0.85, 1.15)
        period = RNG.uniform(0.6, 1.4)
        t = RNG.uniform(0, period)
        while t < d - 0.3:
            chirp_d = 0.12
            n = int(chirp_d * SR)
            pulses = (np.sin(2 * np.pi * 42 * np.arange(n) / SR) > 0.2).astype(float)
            c = tone(f, chirp_d) * pulses * np.hanning(n) * RNG.uniform(0.2, 0.5)
            place(x, c, t)
            t += period * RNG.uniform(0.8, 1.2)
    return x


def amb_night():
    d = 16.0
    wind = lowpass(pink(d), 400) * 0.35
    x = wind + crickets(d, 1.4) * 0.8
    return norm(loopify(x, 1.0), 0.45)


def amb_day():
    d = 18.0
    wind = lowpass(pink(d), 600) * 0.4 * (0.7 + 0.3 * np.sin(2 * np.pi * t_axis(d) / 9))
    birds = np.zeros(int(d * SR))
    for _ in range(7):
        at = RNG.uniform(0.5, d - 2)
        for k in range(RNG.integers(2, 5)):
            b = RNG.uniform(0.06, 0.14)
            f0 = RNG.uniform(2200, 3600)
            place(birds, tone(glide(f0, f0 * RNG.uniform(0.7, 1.4), b), b) * np.hanning(int(b * SR)) * 0.25, at + k * 0.13)
    x = wind + reverb(birds, 0.5, 1.0, 0.4)[:len(wind)] * 0.5 + crickets(d, 0.4) * 0.25
    return norm(loopify(x, 1.0), 0.4)


def amb_water():
    d = 12.0
    t = t_axis(d)
    lap = lowpass(white(d), 700) * (0.4 + 0.6 * np.clip(np.sin(2 * np.pi * t / 2.6) + np.sin(2 * np.pi * t / 4.1 + 1), 0, None))
    trickle = np.zeros(len(t))
    for _ in range(40):
        b = RNG.uniform(0.03, 0.07)
        f0 = RNG.uniform(600, 1300)
        place(trickle, tone(glide(f0, f0 * 1.6, b), b) * np.hanning(int(b * SR)) * RNG.uniform(0.05, 0.18), RNG.uniform(0, d - 0.1))
    return norm(loopify(lap + trickle, 0.8), 0.45)


def amb_rain():
    d = 10.0
    hiss = highpass(pink(d), 800) * 0.5
    drops = crunch(900, d, (1500, 6000), 0.008, 0.5)
    return norm(loopify(lowpass(hiss + drops, 7000), 0.8), 0.55)


def amb_wind():
    d = 16.0
    x = sweep_filter(pink(d), lambda u: 350 + 250 * math.sin(2 * math.pi * u * 2) + 150 * math.sin(2 * math.pi * u * 5), 0.4, 2048)
    howl = bandpass(white(d), 520, 25) * (0.5 + 0.5 * np.sin(2 * np.pi * t_axis(d) / 5.3)) * 0.6
    return norm(loopify(x + howl, 1.2), 0.5)


def amb_swamp():
    d = 16.0
    x = lowpass(pink(d), 300) * 0.3 + crickets(d, 0.8, 3600) * 0.5
    for _ in range(9):  # frogs
        at = RNG.uniform(0.3, d - 1.2)
        f = RNG.uniform(110, 190)
        for k in range(RNG.integers(2, 4)):
            b = 0.16
            n = int(b * SR)
            croak = sum(tone(f * h, b) / h for h in (1, 2, 3, 4)) * np.hanning(n) * (np.sin(2 * np.pi * 30 * np.arange(n) / SR) > 0)
            place(x, lowpass(croak, 1200) * 0.35, at + k * 0.22)
    return norm(loopify(x, 1.0), 0.45)


def amb_jungle():
    d = 16.0
    x = lowpass(pink(d), 800) * 0.25 + crickets(d, 2.0, 5200) * 0.5
    birds = np.zeros(int(d * SR))
    for _ in range(10):
        at = RNG.uniform(0.3, d - 1.5)
        f0 = RNG.uniform(900, 1800)
        for k in range(RNG.integers(2, 6)):
            b = 0.1
            place(birds, tone(glide(f0, f0 * 1.5, b), b) * np.hanning(int(b * SR)) * 0.3, at + k * 0.16)
    return norm(loopify(x + reverb(birds, 0.6, 1.2, 0.5)[:len(x)] * 0.6, 1.0), 0.45)


def amb_surf():
    """User request (a beach style): surf - three waves a loop swelling,
    breaking and washing back up the sand, a gull or two far off."""
    d = 16.0
    t = t_axis(d)
    x = lowpass(pink(d), 500) * 0.25
    period = d / 3
    for k in range(3):
        u = ((t - k * period - 0.4) % d) / period
        swell = np.clip(u / 0.35, 0, 1) ** 2 * (u < 0.35)
        crash = np.exp(-np.clip(u - 0.35, 0, None) / 0.12) * (u >= 0.35)
        wash = np.exp(-np.clip(u - 0.4, 0, None) / 0.35) * (u >= 0.4)
        x += lowpass(pink(d), 400) * swell * 0.6
        x += highpass(pink(d), 900) * crash * 0.55
        x += bandpass(white(d), 2500, 1800) * wash * 0.25
    for _ in range(2):
        at = RNG.uniform(1.0, d - 2.0)
        for k in range(RNG.integers(2, 4)):
            b = 0.28
            n = int(b * SR)
            call = sum(tone(glide(1350 * h, 950 * h, b), b) / h for h in (1, 2, 3)) * np.hanning(n)
            place(x, lowpass(call, 3500) * 0.06, at + k * 0.33)
    return norm(loopify(x, 1.2), 0.5)


def amb_camp():
    """The main screen's camp at night: the fire crackling and breathing,
    the lake lapping at the dock, a little wind. Its crickets are a loop of
    their own (camp_crickets_loop) that CampCrickets swells and hushes."""
    d = 16.0
    t = t_axis(d)
    wind = lowpass(pink(d), 350) * 0.22
    roar = lowpass(pink(d), 220) * 0.35 * (0.8 + 0.2 * np.sin(2 * np.pi * t / 3.2))
    crackle = crunch(320, d, (1200, 5200), 0.006, 0.8)
    pops = np.zeros(len(t))
    for _ in range(16):
        g = 0.03
        pop = bandpass(white(g), RNG.uniform(1800, 3500), 2000) * env_ad(int(g * SR), 0.0005, 0.006)
        place(pops, pop * RNG.uniform(0.4, 1.0), RNG.uniform(0, d - g))
    lap = lowpass(white(d), 600) * (0.3 + 0.7 * np.clip(np.sin(2 * np.pi * t / 3.4) + np.sin(2 * np.pi * t / 5.3 + 1), 0, None))
    fire = roar + crackle * 0.45 + pops * 0.7
    # The fire 20% quieter (user feedback), the rest as it was: levelled by
    # the mix with the fire at full.
    level = 0.45 / np.max(np.abs(loopify(wind + fire + lap * 0.12, 1.0)))
    return loopify(wind + fire * 0.8 + lap * 0.12, 1.0) * level


def camp_crickets_loop():
    """User feedback: the camp's crickets were too sharp. Softer chirps -
    each pulse a rounded swell, not a gated tone, a little low-passed - some
    near, more far off and duller; long enough not to be heard repeating."""
    d = 24.0
    x = np.zeros(int(d * SR))
    for v in range(7):
        near = v < 2
        f = 4100 * RNG.uniform(0.88, 1.1)
        period = RNG.uniform(0.7, 1.5)
        rate = RNG.uniform(30, 45)
        gain = RNG.uniform(0.35, 0.5) if near else RNG.uniform(0.12, 0.25)
        t = RNG.uniform(0, period)
        while t < d - 0.3:
            chirp_d = RNG.uniform(0.1, 0.16)
            n = int(chirp_d * SR)
            pulses = np.sin(np.pi * rate * np.arange(n) / SR) ** 2
            c = tone(f, chirp_d) * pulses * np.hanning(n) * gain * RNG.uniform(0.7, 1.0)
            place(x, c if near else lowpass(c, 3000), t)
            t += period * RNG.uniform(0.8, 1.25)
    return norm(loopify(lowpass(x, 6000), 1.0), 0.45)


# --- music ---------------------------------------------------------------------

def pad(freqs, d, vib=0.004, bright=1400):
    t = t_axis(d)
    x = np.zeros(len(t))
    for f in freqs:
        for det in (-0.004, 0.0, 0.005):
            ff = f * (1 + det) * (1 + vib * np.sin(2 * np.pi * RNG.uniform(0.1, 0.3) * t + RNG.uniform(0, 6)))
            saw = sum(tone(ff * k, d) / k for k in range(1, 7))
            x += saw
    return lowpass(x, bright)


def music_day():
    """Eerie calm: slow minor pads (A minor -> F -> D minor -> E), soft bell."""
    bar = 6.0
    chords = [(110, 131, 165, 220), (87.3, 131, 175, 220), (73.4, 147, 175, 220), (82.4, 123, 165, 208)]
    d = bar * len(chords)
    x = np.zeros(int(d * SR))
    for i, ch in enumerate(chords):
        p = pad(ch, bar + 2.0, bright=900)
        n = len(p)
        env = np.clip(np.minimum(np.arange(n) / (1.5 * SR), (n - np.arange(n)) / (2.0 * SR)), 0, 1)
        place(x, p * env * 0.25, i * bar)
    tail = int(2.0 * SR)
    x[:tail] += x[-tail:] if len(x) > tail else 0
    for i in range(10):
        place(x, bell(RNG.choice([440, 523, 659, 880]), 2.0, tau=0.8) * 0.12, RNG.uniform(0, d - 2))
    return norm(loopify(reverb(x, 0.7, 2.5, 0.35)[:len(x)], 2.0), 0.4)


def pluck(freq, dur, decay=0.996):
    """A plucked string (Karplus-Strong): a lute's note."""
    n = int(dur * SR)
    period = max(2, int(SR / freq))
    buf = RNG.uniform(-1, 1, period)
    out = np.zeros(n)
    for i in range(n):
        j = i % period
        out[i] = buf[j]
        buf[j] = decay * 0.5 * (buf[j] + buf[(j + 1) % period])
    return lowpass(out, 3000)


def music_camp():
    """The main screen: warm and a little wistful, like an MMO's camp by
    night - soft pads (D, B minor, G, A) under a lute picking the chords."""
    bar = 4.0
    chords = [(147, 185, 220, 294), (123, 147, 185, 247), (98, 147, 196, 247), (110, 139, 165, 220)] * 2
    d = bar * len(chords)
    x = np.zeros(int(d * SR))
    for i, ch in enumerate(chords):
        p = pad(ch, bar + 2.0, bright=800)
        n = len(p)
        env = np.clip(np.minimum(np.arange(n) / (1.2 * SR), (n - np.arange(n)) / (2.0 * SR)), 0, 1)
        place(x, p * env * 0.12, i * bar)
        # The lute: up and down the chord, an octave up, in eighths.
        notes = [ch[1] * 2, ch[2] * 2, ch[3] * 2, ch[2] * 2, ch[1] * 2, ch[2] * 2, ch[3] * 2, ch[0] * 4]
        if i % 2 == 1:
            notes = notes[:6] + [ch[3] * 2, ch[2] * 2]
        for k, f in enumerate(notes):
            place(x, pluck(f, 1.6) * (0.5 if k % 4 == 0 else 0.32), i * bar + k * 0.5)
    tail = int(2.0 * SR)
    x[:tail] += x[-tail:]
    return norm(loopify(reverb(x, 0.6, 2.0, 0.3)[:len(x)], 2.0), 0.4)


def music_night():
    """The hunt: low pulsing drone, a heartbeat, dissonant string swells."""
    d = 24.0
    t = t_axis(d)
    drone = pad((55, 58.3, 82.4), d, 0.006, 500) * 0.3
    pulse = np.zeros(len(t))
    beat = heartbeat_loop()
    k = 0.0
    while k < d - 1:
        place(pulse, beat * 0.6, k)
        k += 0.85
    swell = pad((233, 247, 311), d, 0.01, 2200) * (0.5 + 0.5 * np.sin(2 * np.pi * t / 12 - 1.5)) ** 3 * 0.15
    ticks = np.zeros(len(t))
    for i in range(int(d / 0.425)):
        place(ticks, bandpass(white(0.02), 3000, 800) * np.hanning(int(0.02 * SR)) * 0.15, i * 0.425)
    return norm(loopify(drone + pulse + swell + ticks, 1.5), 0.5)


SOUNDS = {
    "cast": cast, "plop": plop, "nibble": nibble, "splash": lambda: splash(1.0), "splash_small": lambda: splash(0.4),
    "reel_loop": reel_loop, "creak_loop": creak_loop, "snap": snap, "perfect": perfect, "catch": catch_ok,
    "fail": fail, "ignite": ignite, "extinguish": extinguish, "flash": flash,
    "step_soft": lambda: step("soft"), "step_hard": lambda: step("hard"), "step_wood": lambda: step("wood"),
    "step_snow": lambda: step("snow"), "chain_loop": chain_loop, "whisper": whisper, "moan": moan,
    "emerge": emerge, "cage": cage, "heartbeat_loop": heartbeat_loop, "offering": offering,
    "rock_flip": rock_flip, "flutter": flutter, "chop": chop, "gunshot": gunshot, "tap": tap, "swipe_hit": whoosh_hit, "flop": flop, "thunder": thunder, "dragon_roar": dragon_roar,
    "dragon_growl": dragon_growl, "caw": caw,
    "escape": escape_sparkle,
    "amb_night": amb_night, "amb_day": amb_day, "amb_water": amb_water, "amb_rain": amb_rain,
    "amb_wind": amb_wind, "amb_swamp": amb_swamp, "amb_jungle": amb_jungle, "amb_surf": amb_surf,
    "music_day": music_day, "music_night": music_night,
    "ui_click": ui_click, "ui_open": ui_open, "ui_close": ui_close, "coins": coins,
    "amb_camp": amb_camp, "camp_crickets_loop": camp_crickets_loop, "music_camp": music_camp,
}


def write_wav(path, x):
    data = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def main():
    args = [a for a in sys.argv[1:]]
    only = None
    if "--only" in args:
        only = args[args.index("--only") + 1].split(",")
        del args[args.index("--only"):args.index("--only") + 2]
    out = args[0] if args else os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
    os.makedirs(out, exist_ok=True)
    for name, fn in SOUNDS.items():
        if only and name not in only:
            continue
        global RNG
        RNG = np.random.default_rng(zlib.crc32(name.encode()))
        x = fn()
        write_wav(os.path.join(out, name + ".wav"), x)
        print("wrote", name, "%.2fs" % (len(x) / SR), flush=True)


if __name__ == "__main__":
    main()
