"""Звуки событий Shadow Commandos Zone (TASK-311): синтез с нуля, без чужих записей.

python3 tool/generate_combat_sounds.py — пишет assets/audio/effects/combat-*.wav.
"""
import array
import math
import random
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / 'assets/audio/effects'
TAU = 2 * math.pi


def tone(seconds, start, end=None, decay=6.0, shape=math.sin, level=1.0, delay=0.0):
    """Тон, скользящий от start к end Гц и затухающий."""
    end = end or start
    phase, out = 0.0, [0.0] * int(delay * RATE)
    for i in range(int(seconds * RATE)):
        t = i / RATE
        phase += TAU * start * (end / start) ** (t / seconds) / RATE
        out.append(level * shape(phase) * math.exp(-decay * t) * min(1, t / 0.002))
    return out


def noise(seconds, smooth, decay, level=1.0, delay=0.0, seed=1):
    """Шум; smooth 0..1 — насколько глухой."""
    rnd, last, out = random.Random(seed), 0.0, [0.0] * int(delay * RATE)
    for i in range(int(seconds * RATE)):
        last = last * smooth + rnd.uniform(-1, 1) * (1 - smooth)
        out.append(level * last / (1 - smooth) ** 0.5 * math.exp(-decay * i / RATE))
    return out


def buzz(phase):
    return math.tanh(2.5 * math.sin(phase))


def metal(seconds, base, decay, level=1.0, delay=0.0):
    parts = [(1, 1), (1.59, 0.7), (2.41, 0.55), (3.53, 0.4), (4.77, 0.25)]
    return mix(*[tone(seconds, base * k, decay=decay * (0.7 + 0.3 * k), level=level * a * 0.5, delay=delay) for k, a in parts])


def mix(*tracks):
    return [sum(t[i] for t in tracks if i < len(t)) for i in range(max(map(len, tracks)))]


SOUNDS = {
    # Глухой удар.
    'hit': (0.85, mix(tone(0.2, 210, 65, 16), noise(0.1, 0.55, 40, 0.8))),
    # Звон отбитого клинка.
    'shield': (0.7, mix(metal(0.45, 940, 9), noise(0.03, 0.0, 120, 0.5))),
    # Удар и две ноты вверх.
    'kill': (0.9, mix(tone(0.2, 190, 60, 15), noise(0.08, 0.5, 45, 0.7), tone(0.18, 523, decay=12, level=0.55, delay=0.06), tone(0.3, 784, decay=9, level=0.6, delay=0.15))),
    # Тяжёлый удар и спад.
    'death': (0.9, mix(tone(0.7, 300, 70, 4.5, buzz, 0.55), noise(0.25, 0.8, 14, 0.7), tone(0.35, 110, 45, 7))),
    # Вспышка: хлопок и шипение с высоким спадом.
    'flash': (0.75, mix(noise(0.45, 0.05, 9, 0.6), tone(0.4, 2600, 700, 8, level=0.5), tone(0.12, 160, 80, 25, level=0.8))),
    # Капкан: щелчок пружины и лязг зубьев.
    'trap': (0.85, mix(noise(0.02, 0.0, 160, 0.9), metal(0.3, 430, 15, 0.9, 0.035), noise(0.04, 0.2, 80, 0.9, 0.035, 2), tone(0.12, 140, 80, 25, delay=0.035))),
    # Две короткие ноты.
    'pickup': (0.55, mix(tone(0.09, 880, decay=22), tone(0.16, 1319, decay=18, delay=0.06))),
}


for name, (peak, samples) in SOUNDS.items():
    top = max(map(abs, samples))
    tail = int(0.01 * RATE)
    for i in range(tail):
        samples[-1 - i] *= i / tail
    data = array.array('h', (round(s / top * peak * 32767) for s in samples))
    with wave.open(str(OUT / f'combat-{name}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data.tobytes())
    print(name, len(samples) / RATE)
