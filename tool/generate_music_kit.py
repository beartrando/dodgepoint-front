#!/usr/bin/env python3
"""
Набор звуков адаптивной музыки (TASK-279): одиночные удары и ноты, из которых приложение само собирает музыку по ходу боя
(lib/infrastructure/audio/adaptive). Тембры — как у песен из generate_viking_music.py; всё синтезируется, без сэмплов.
Нужен numpy.

Запуск:  python3 tool/generate_music_kit.py   →  assets/audio/music/kit.pcm
Файл: длина описания (uint32, little-endian), описание JSON {rate, sounds: {имя: [{note, at, size}]}}, дальше int16 моно.
note — высота по MIDI; у ударных 0. Соседние ноты приложение получает, меняя скорость.
"""
import json, os, struct
import numpy as np

SR = 22050
rng = np.random.RandomState(8)
VOW_O = ((430, 90, 1), (760, 110, .6), (2400, 200, .08))
VOW_A = ((620, 100, 1), (1020, 120, .6), (2500, 200, .10))


def hz(note): return 440 * 2 ** ((note - 69) / 12)
def time(sec): return np.arange(int(sec * SR)) / SR
def formant(f, F): return sum(g / (1 + ((f - c) / w) ** 2) for c, w, g in F)


def env(n, a, r):
    e = np.ones(n); a, r = int(a * SR), int(r * SR)
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    e[n - r:] = np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return e


def band(x, lo, hi):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(F / np.sqrt(1 + (f / hi) ** 6) * (1 - 1 / (1 + (f / max(lo, 1)) ** 4)), len(x))


def tones(freq, n, amps):
    ph = 2 * np.pi * np.cumsum(np.broadcast_to(freq, n)) / SR + rng.rand() * 6.28
    return sum(a * np.sin(k * ph) for k, a in amps if a > 1e-4)


def hall(x, wet, tail):
    """Зал прямо в звуке: в приложении эха нет."""
    m = int(tail * SR); u = np.arange(m) / SR
    ir = band(rng.randn(m), 110, 2800) * np.exp(-u / (tail / 4)) * np.minimum(1, u / .02); ir /= np.sqrt((ir ** 2).sum())
    n = len(x) + m; size = 1 << (n - 1).bit_length()
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:n] * wet
    y[:len(x)] += x
    return y * env(n, 0, .1)


def drum(f, dec, hit, sec):
    out = np.zeros(int(sec * SR))
    for _ in range(3):         # бьют трое не совсем вместе
        t = time(sec - .02); x = np.zeros(len(t)); g = f * rng.uniform(.97, 1.03)
        for r, a, q in ((1, 1, 1), (1.59, .5, .55), (2.14, .3, .4), (2.65, .18, .3)):
            x += a * np.sin(2 * np.pi * g * r * (t + .0105 * (1 - np.exp(-t / .03))) + rng.rand()) * np.exp(-t / (dec * q))
        skin = band(rng.randn(len(t)), 150, 1500); x += hit * skin / skin.std() * np.exp(-t / .018)
        at = rng.randint(0, 330); out[at:at + len(x)] += x * np.minimum(1, t / .0015)
    return hall(out * env(len(out), 0, .05), .22, .5)


def stick():
    t = time(.09)
    return band(rng.randn(len(t)), 900, 2600) * np.exp(-t / .012)


def chop(note):                # короткий смычок по низкой струне, с перегрузом
    f = hz(note); t = time(.34); g = f * (1 + .02 * np.exp(-t / .02))
    x = sum(tones(g * 2 ** (c / 1200) / 2, len(t), [(1, .35), (2, 1)] + [
        (2 * k, (.8 / k) * (1 + 1.2 * np.exp(-((k * f - 480) / 200) ** 2)) / (1 + (k * f / 1100) ** 4)) for k in range(2, 16)]) for c in (-6, 6))
    return np.tanh(.9 * x * (.45 + .55 * np.exp(-t / .07))) * env(len(t), .004, .06)


def drone(note):               # тянущийся гул: приложение кладёт ноты внахлёст
    f = hz(note); t = time(3.2)
    x = tones(f / 2, len(t), [(1, .4), (2, 1), (3, .3), (4, .3), (6, .1)])
    for ratio, v in ((1, .5), (1.5, .3), (2, .2)):
        x += v * tones(f * ratio * (1 + .002 * np.sin(2 * np.pi * 5 * t)), len(t), [(k, 1 / k / (1 + (k * f * ratio / 1000) ** 4)) for k in range(1, 20)])
    return x * env(len(t), .4, 1)


def choir(note, vowel):
    t = time(1.7); out = np.zeros(len(t) + 700)
    for v in range(9):
        f = hz(note) * (.5 if v % 4 == 3 else 1) * 2 ** (rng.uniform(-13, 13) / 1200)
        w = (1 + .004 * np.clip(t - .3, 0, 1) * np.sin(2 * np.pi * rng.uniform(4.2, 5.2) * t + rng.rand() * 6)) * 2 ** (-1 / 12 * np.exp(-t / .06))
        x = tones(f * w, len(t), [(k, formant(k * f, vowel) / k ** .3) for k in range(1, int(3600 / f))])
        at = rng.randint(0, 600); out[at:at + len(t)] += x * env(len(t), .06, .3) * (.7 + .3 * np.exp(-t / .4))
    return hall(out, .5, .6)


def horn(note):
    t = time(1.7); f = hz(note) * 2 ** (-1.5 / 12 * np.exp(-t / .07)); ph = 2 * np.pi * np.cumsum(f) / SR
    br = .35 + .65 * np.sin(np.pi * np.minimum(1, t / t[-1]))
    return hall(sum(np.sin(k * ph) / k ** .6 * br ** (1 + k * .35) for k in range(1, 14)) * env(len(t), .08, .4), .7, .6)


def growl(note):               # горловое пение: хрип октавой ниже
    f = hz(note) / 2; t = time(1.1); T = t[-1]
    f0 = f * (1 + .006 * band(rng.randn(len(t)), 1, 12) * 8); ph = 2 * np.pi * np.cumsum(f0) / SR; c = 420 + 420 * np.sin(np.pi * t / T)
    x = sum((1 if k % 2 == 0 else .55) / k ** .25 * np.sin(k * ph) * (1 / (1 + ((k * f - c) / 90) ** 2) + .35 / (1 + ((k * f - 220) / 90) ** 2)) for k in range(1, 50))
    return hall(x * env(len(t), .05, .2), .35, .4)


def shout():
    t = time(.42); out = np.zeros(len(t) + 900)
    for _ in range(12):
        f = 147 * rng.uniform(1.1, 1.9); w = 2 ** (-6 / 12 * t / t[-1]); at = rng.randint(0, 900)
        out[at:at + len(t)] += tones(f * w, len(t), [(k, formant(k * f, VOW_A) / k ** .2) for k in range(1, int(3600 / f))]) * env(len(t), .03, .25)
    return hall(out, .5, .5)


SOUNDS = dict(
    big=[(0, drum(52, .26, .35, .8)) for _ in range(3)], mid=[(0, drum(84, .15, .55, .5)) for _ in range(3)], stick=[(0, stick()) for _ in range(2)],
    chop=[(n, chop(n)) for n in range(33, 58, 4)], drone=[(n, drone(n)) for n in (34, 39, 44)],
    choir=[(n, choir(n, VOW_O)) for n in (46, 50, 54, 58, 62)], cry=[(n, choir(n, VOW_A)) for n in (50, 54, 58, 62, 66)],
    horn=[(n, horn(n)) for n in (47, 52, 57, 62)], growl=[(n, growl(n)) for n in (36, 40)], shout=[(0, shout()) for _ in range(2)])
index, data, at = {}, [], 0
for name, takes in SOUNDS.items():
    for note, x in takes:
        x = x / np.abs(x).max() * .98
        index.setdefault(name, []).append(dict(note=note, at=at, size=len(x))); data.append((x * 32767).astype("<i2")); at += len(x)
head = json.dumps(dict(rate=SR, sounds=index)).encode(); head += b" " * (-len(head) % 4)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "music", "kit.pcm")
with open(out, "wb") as w: w.write(struct.pack("<I", len(head)) + head + np.concatenate(data).tobytes())
for name, takes in SOUNDS.items(): print("%-6s %d × %.1f с, средняя громкость %.2f" % (name, len(takes), len(takes[0][1]) / SR, np.sqrt((takes[0][1] ** 2).mean()) / np.abs(takes[0][1]).max()))
print("%.2f МБ" % (os.path.getsize(out) / 1e6))
