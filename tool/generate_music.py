#!/usr/bin/env python3
"""
Генератор фоновой музыки битвы в стиле 8-битных приставок (оригинальная композиция).

Каналы как у NES: два пульса (скважность 12.5/25/50%), 4-битный ступенчатый
треугольник для баса и шум на 15-битном LFSR для ударных. Без зависимостей,
только стандартная библиотека; mp3 кодирует ffmpeg.

Запуск:  python3 tool/generate_music.py  →  assets/audio/music/battle.mp3
Трек бесшовно зациклен: длина ровно кратна такту.
"""
import math
import os
import random
import struct
import subprocess
import sys
import wave

RATE = 44100
BPM = 150
SIXTEENTH = 60 / BPM / 4          # длительность 1/16, сек
BAR = 16                          # шестнадцатых в такте

OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "audio", "music")
OUT_MP3 = os.path.join(OUT_DIR, "battle.mp3")

NOTE_INDEX = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5,
              "F#": 6, "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}


def freq(note: str) -> float:
    name, octave = note[:-1], int(note[-1])
    midi = 12 * (octave + 1) + NOTE_INDEX[name]
    return 440.0 * 2 ** ((midi - 69) / 12)


def parse(line: str):
    """'E5:2 A5:2 -:4' → [(note|None, 16ths)]"""
    out = []
    for token in line.split():
        note, length = token.split(":")
        out.append((None if note == "-" else note, float(length)))
    return out


# ---------------------------------------------------------------- композиция

CHORDS = {
    "Am": ["A", "C", "E"], "F": ["F", "A", "C"], "C": ["C", "E", "G"], "G": ["G", "B", "D"],
    "E": ["E", "G#", "B"], "Dm": ["D", "F", "A"], "Bb": ["Bb", "D", "F"],
}

INTRO = ["Am", "F", "C", "G"]
VERSE = ["Am", "F", "C", "G", "Am", "F", "G", "E"]
BRIDGE = ["Dm", "Am", "Bb", "E", "Dm", "Am", "E", "E"]

LEAD_VERSE = [
    "E5:2 A5:2 E5:2 C5:2 D5:2 E5:4 C5:2",
    "A4:2 C5:2 F5:4 E5:2 D5:2 C5:4",
    "C5:2 E5:2 G5:4 E5:2 D5:2 C5:2 B4:2",
    "D5:4 B4:2 G4:2 B4:2 D5:2 G5:2 -:2",
    "A5:3 G5:1 E5:2 C5:2 E5:2 A5:2 B5:2 C6:2",
    "C6:4 A5:2 F5:2 A5:2 C6:2 D6:2 C6:2",
    "B5:2 G5:2 D5:2 G5:2 B5:4 A5:2 G5:2",
    "G#5:4 E5:2 B4:2 G#4:2 B4:2 E5:4",
]

LEAD_BRIDGE = [
    "F5:6 E5:2 D5:4 A4:4",
    "C5:6 B4:2 A4:4 E5:4",
    "D5:6 C5:2 Bb4:4 F5:4",
    "E5:8 G#5:4 B5:4",
    "A5:6 G5:2 F5:4 D5:4",
    "E5:6 D5:2 C5:4 A4:4",
    "B4:4 D5:4 E5:4 G#5:4",
    "B5:8 -:4 E5:2 G#5:2",
]

# Структура: (аккорды, мелодия или None, режим второго пульса)
SECTIONS = [
    (INTRO, None, "arp"),
    (VERSE, LEAD_VERSE, "arp"),
    (VERSE, LEAD_VERSE, "double"),
    (BRIDGE, LEAD_BRIDGE, "arp"),
]

# ---------------------------------------------------------------- синтез


class Track:
    def __init__(self, seconds: float):
        self.buf = [0.0] * int(seconds * RATE)

    def add(self, start: float, samples):
        i0 = int(start * RATE)
        buf = self.buf
        n = len(buf)
        for k, v in enumerate(samples):
            i = i0 + k
            if i >= n:
                i -= n          # хвост заворачиваем в начало — бесшовный цикл
            buf[i] += v


def quantize(v: float, levels: int = 16) -> float:
    """4-битная громкость, как у APU."""
    return round(v * (levels - 1)) / (levels - 1)


def pulse(f: float, dur: float, duty: float, vol: float, vibrato: bool = False):
    n = int(dur * RATE)
    gate = int(n * 0.92)
    phase = 0.0
    out = []
    for i in range(n):
        t = i / RATE
        ff = f
        if vibrato and t > 0.18:
            ff *= 1 + 0.004 * math.sin(2 * math.pi * 5.5 * t)
        phase = (phase + ff / RATE) % 1.0
        # огибающая: быстрая атака, спад к 70%, релиз в конце гейта
        if i < 200:
            env = i / 200
        else:
            env = max(0.7, 1 - (t - 200 / RATE) * 1.5)
        if i > gate:
            env *= max(0.0, 1 - (i - gate) / max(1, n - gate))
        level = quantize(vol * env)
        out.append(level if phase < duty else -level)
    return out


def triangle(f: float, dur: float, vol: float):
    """32-ступенчатый треугольник, как у NES."""
    n = int(dur * RATE)
    gate = int(n * 0.85)
    phase = 0.0
    out = []
    for i in range(n):
        phase = (phase + f / RATE) % 1.0
        step = int(phase * 32)
        v = (step if step < 16 else 31 - step) / 15 * 2 - 1
        env = 1.0 if i < gate else 0.0
        out.append(v * vol * env)
    return out


class Lfsr:
    def __init__(self):
        self.reg = 1

    def next(self, short: bool = False) -> int:
        tap = 6 if short else 1
        bit = (self.reg & 1) ^ ((self.reg >> tap) & 1)
        self.reg = (self.reg >> 1) | (bit << 14)
        return self.reg & 1


LFSR = Lfsr()


def noise(dur: float, vol: float, hold: int, decay: float, short: bool = False):
    n = int(dur * RATE)
    out = []
    v = 0
    for i in range(n):
        if i % hold == 0:
            v = 1 if LFSR.next(short) else -1
        env = math.exp(-i / RATE * decay)
        out.append(v * quantize(vol * env))
    return out


def kick(vol: float):
    n = int(0.12 * RATE)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        f = 50 + 110 * math.exp(-t * 35)
        phase = (phase + f / RATE) % 1.0
        step = int(phase * 32)
        v = (step if step < 16 else 31 - step) / 15 * 2 - 1
        out.append(v * vol * math.exp(-t * 18))
    return out


def snare(vol: float):
    return noise(0.14, vol, hold=2, decay=22)


def hat(vol: float, open_: bool = False):
    return noise(0.09 if open_ else 0.03, vol, hold=1, decay=30 if open_ else 120, short=True)


# ---------------------------------------------------------------- аранжировка


def chord_notes(chord: str, octave: int):
    names = CHORDS[chord]
    root = NOTE_INDEX[names[0]]
    notes = []
    for name in names:
        o = octave + (1 if NOTE_INDEX[name] < root else 0)
        notes.append(f"{name}{o}")
    return notes


def render() -> list:
    total_bars = sum(len(chords) for chords, _, _ in SECTIONS)
    seconds = total_bars * BAR * SIXTEENTH
    track = Track(seconds)

    bar_index = 0
    for chords, lead, mode in SECTIONS:
        for b, chord in enumerate(chords):
            t0 = bar_index * BAR * SIXTEENTH

            # Бас: октавные восьмые на треугольнике.
            root = CHORDS[chord][0]
            for k in range(8):
                note = f"{root}{2 if k % 2 == 0 else 3}"
                track.add(t0 + k * 2 * SIXTEENTH, triangle(freq(note), 2 * SIXTEENTH, 0.30))

            # Ударные: бочка на 1 и 3 (+ «и» четвёртой), малый на 2 и 4, хэт восьмыми.
            for beat in range(4):
                tb = t0 + beat * 4 * SIXTEENTH
                if beat in (0, 2):
                    track.add(tb, kick(0.42))
                else:
                    track.add(tb, snare(0.22))
                track.add(tb, hat(0.06))
                track.add(tb + 2 * SIXTEENTH, hat(0.06, open_=(beat == 3)))
            track.add(t0 + 14 * SIXTEENTH, kick(0.3))

            # Второй пульс: быстрое арпеджио тридцать вторыми или дубль мелодии.
            if mode == "arp" or lead is None:
                tones = chord_notes(chord, 4) + [chord_notes(chord, 5)[0]]
                pattern = [0, 1, 2, 3, 2, 1]
                step = SIXTEENTH / 2
                for k in range(BAR * 2):
                    note = tones[pattern[k % len(pattern)]]
                    track.add(t0 + k * step, pulse(freq(note), step, 0.125, 0.10))

            # Мелодия: пульс 25% (в повторе — 50% и дубль октавой ниже на 12.5%).
            if lead is not None:
                t = t0
                for note, length in parse(lead[b]):
                    dur = length * SIXTEENTH
                    if note:
                        duty = 0.5 if mode == "double" else 0.25
                        long_note = length >= 4
                        track.add(t, pulse(freq(note), dur, duty, 0.22, vibrato=long_note))
                        if mode == "double":
                            low = note[:-1] + str(int(note[-1]) - 1)
                            track.add(t, pulse(freq(low), dur, 0.125, 0.10, vibrato=long_note))
                    t += dur

            bar_index += 1

    return track.buf


def main():
    buf = render()
    peak = max(abs(v) for v in buf) or 1.0
    gain = 0.89 / peak
    os.makedirs(OUT_DIR, exist_ok=True)
    wav_path = OUT_MP3[:-4] + ".wav"
    with wave.open(wav_path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(v * gain * 32767)) for v in buf))
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path,
         "-ac", "2", "-codec:a", "libmp3lame", "-b:a", "160k", OUT_MP3],
        check=True,
    )
    os.remove(wav_path)
    print(f"{OUT_MP3}: {len(buf) / RATE:.1f}s")


if __name__ == "__main__":
    random.seed(8)
    sys.exit(main())
