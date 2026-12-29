#!/usr/bin/env python3
"""
Генератор боевых тем в духе музыки викингов (оригинальные мелодии).

Низкий гул, смычковые струны, мужской хор, горловое пение, рог и большие барабаны —
всё синтезируется, без сэмплов. Треки зациклены: хвосты и реверберация завёрнуты в начало.
Нужны numpy и ffmpeg.

Запуск:  python3 tool/generate_viking_music.py 2-oars [папка] [--wav]
         →  build/music/vikings/2-oars.mp3   (имена — ключи SONGS)
         →  build/music/saga/1-fjord.mp3    (имена — ключи SAGA)
         →  build/music/raid/1-charge.mp3   (имена — ключи RAID)
В хранилище, откуда их берёт игра, — tools/make/music/upload.py корневого репозитория. В git песни не кладём.
"""
import os, re, subprocess, sys, wave
import numpy as np

VOW_O = ((430, 90, 1), (760, 110, .6), (2400, 200, .08))
VOW_A = ((620, 100, 1), (1020, 120, .6), (2500, 200, .10))
ROLL = tuple((3 + k / 6, .4 + .1 * k) for k in range(1, 6))

# bar — такт в сэмплах; roots — басы по два такта; chants — (мелодия, такт, гласная, голосов);
# growls — (такт, доля, длина); horns, harps — (мелодия, такт); shouts — (такт, доля);
# drums(такт) → удары (доля, сила): большие, средние, число тиков палочек.
SONGS = {}


def hall(b):
    full, quiet = b >= 12, b < 4
    big = ((0, 1), (2, .85)) if quiet else ((0, 1), (1.5, .6), (2, .95), (3.5, .55))
    mid = () if b < 2 else ((3, .5), (3.5, .6)) if quiet else ((.75, .4), (1, .8), (2.75, .45), (3, .85))
    if full: mid += ((.5, .4), (1.75, .4), (2.5, .5))
    if b % 4 == 3 and not quiet: mid += ROLL
    return big, mid, 0 if quiet else 8


HALL_A = "D3:3 F3:1 G3:2 F3:1 D3:1 C3:2 D3:1 F3:1 D3:3 -:1"
HALL_B = "F3:3 G3:1 A3:2 G3:1 F3:1 D3:2 F3:1 C3:1 D3:3 -:1"
SONGS["1-hall"] = dict(
    bar=160000, bars=20, throat="D2", roots="D2 D2 D2 C2 Bb1 D2 D2 C2 Bb1 D2",
    chants=[(HALL_A, 4, VOW_O, 8), (HALL_B, 8, VOW_O, 8), (HALL_A, 12, VOW_A, 12), (HALL_B, 16, VOW_A, 12)],
    growls=[(b, s, d) for b in (0, 1, 2, 3, 7, 11, 15, 19)
            for s, d in (((0, 1.5), (1.5, .5), (2, 2)) if b < 4 else ((3, 1),))],
    horns=[("D3:4 A3:3 -:1", 2), ("A3:3 G3:1 D3:3 -:1", 10), ("D3:2 A3:2 D4:3 -:1", 14), ("A3:2 G3:2 D3:3 -:1", 18)],
    drums=hall)


def oars(b):          # гребля: тяжёлый удар на каждый взмах, запевала и ответ
    big = ((0, 1), (2, .85)) + (((2.5, .5),) if b >= 12 else ())
    mid = () if b < 2 else ((1, .45), (3, .7)) + (((3.5, .45),) if b >= 4 else ()) + (((1.5, .4), (.5, .35)) if b >= 12 else ())
    return big, mid + (ROLL if b % 8 == 3 else ()), 4 if b >= 4 else 0


CALL_1, ANSWER_1 = "C3:1 Eb3:1 G3:2 F3:1 Eb3:1 C3:1 -:1", "D3:2 F3:2 D3:1 Bb2:2 -:1"
CALL_2, ANSWER_2 = "C3:1 Eb3:1 Ab3:2 G3:1 F3:1 Eb3:1 -:1", "G3:2 Eb3:2 D3:1 C3:2 -:1"
SONGS["2-oars"] = dict(
    bar=177600, bars=20, throat="C2", roots="C2 C2 C2 Bb1 Ab1 C2 C2 Bb1 Ab1 C2",
    chants=[x for s in (4, 12) for x in ((CALL_1, s, VOW_A, 3), (ANSWER_1, s + 2, VOW_O, 12),
                                         (CALL_2, s + 4, VOW_A, 3), (ANSWER_2, s + 6, VOW_O, 12))],
    growls=[(b, s, 1.6) for b in range(4) for s in (0, 2)] + [(11, 3, 1), (19, 3, 1)],
    horns=[("C3:4 G3:3 -:1", 2), ("G3:2 Eb3:2 C3:3 -:1", 18)],
    shouts=[(b, 3) for b in (7, 11, 15, 19)], drums=oars)


def shields(b):       # стена щитов: быстрее всех, плотные барабаны и выкрики
    if b < 2: return ((0, 1), (1.5, .6), (2.5, .8)), (), 0
    big = ((0, 1), (.75, .6), (1.5, .7), (2.5, .9))
    mid = ((1, .8), (3, .9), (3.5, .5), (3.75, .5))
    if b >= 12: mid += ((2, .45), (2.25, .45), (.5, .35))
    return big, mid + (ROLL if b % 4 == 3 else ()), 8 if b >= 4 else 0


SHIELDS = ("E3:1.5 E3:.5 G3:1 E3:1 B2:1 D3:1 E3:2 F3:1.5 F3:.5 A3:1 F3:1 G3:1 F3:1 C3:2 "
           "D3:1.5 D3:.5 F3:1 A3:1 G3:1 F3:1 D3:2 E3:1.5 F3:.5 E3:1 D3:1 E3:3 -:1")
SONGS["3-shieldwall"] = dict(
    bar=124800, bars=28, throat="E2", roots="E2 E2 E2 F2 D2 E2 E2 E2 E2 F2 D2 E2 E2 E2",
    chants=[(SHIELDS, 4, VOW_O, 8), (SHIELDS, 16, VOW_A, 12)],
    growls=[(b, s, d) for b in (0, 1, 2, 3, 12, 14, 26) for s, d in ((0, 1.5), (1.5, 1), (2.5, 1.5))],
    horns=[("E3:4 B3:3 -:1", 2), ("E3:3 F3:1 E3:4 B3:3 A3:1 E3:3 -:1", 24)],
    shouts=[(b, s) for b in (13, 15) for s in (0, 3)] + [(b, 3) for b in (3, 11, 23, 27)], drums=shields)


def pyre(b):          # погребальный костёр: самая медленная, удары как сердце
    big = ((0, 1), (.5, .55)) + (((2, .8), (2.5, .45)) if b >= 4 else ())
    return big, ((3, .4),) + (((3.5, .5), (1.5, .3)) if b >= 8 else ()) if b >= 4 else (), 0


SONGS["4-pyre"] = dict(
    bar=196800, bars=16, throat="A1", roots="A1 A1 F2 A1 F2 G1 A1 A1",
    chants=[("A2:3 C3:1 F3:2 E3:1 C3:1 E3:3 D3:1 C3:1 B2:1 A2:2", 4, VOW_O, 8),
            ("A3:3 G3:1 F3:2 E3:1 C3:1 D3:3 E3:1 D3:1 B2:1 G2:2", 8, VOW_A, 12),
            ("A2:2 C3:2 E3:4 D3:1 C3:1 B2:1 A2:4 -:1", 12, VOW_O, 12)],
    growls=[(0, 0, 4), (1, 0, 3), (2, 0, 4), (3, 0, 3), (15, 0, 3)],
    horns=[("A2:4 E3:3 -:1", 2), ("E3:4 A3:3 -:1", 12)],
    harps=[("E4:3 D4:1 C4:2 B3:1 A3:1", 6), ("A3:2 C4:2 E4:3 -:1", 12)], drums=pyre)


def whale(b):         # морская дорога: качка на шесть восьмых
    big = ((0, 1),) + (((3, .8),) if b >= 2 else ())
    mid = () if b < 4 else ((2, .5), (5, .65)) + (((3.5, .3), (4, .45)) if b >= 12 else ())
    if b >= 4 and b % 8 == 3: mid += ((4, .6), (4.5, .7), (5.5, .8))
    return big, mid, 6 if b >= 4 else 0


WHALE = ("G3:2 A3:1 Bb3:2 A3:1 G3:3 D3:3 F3:2 G3:1 A3:2 G3:1 F3:3 C3:3 "
         "D3:2 F3:1 Bb3:2 A3:1 F3:3 D3:3 G3:2 F3:1 D3:2 F3:1 G3:5 -:1")
SONGS["5-whale-road"] = dict(
    bar=96000, bars=32, beats=6, throat="G1", roots="G2 G2 G2 F2 Bb1 G2 G2 F2 Bb1 G2 G2 F2 Bb1 G2 G2 G2",
    chants=[(WHALE, 12, VOW_O, 8), (WHALE, 20, VOW_A, 12)],
    growls=[(b, s, 2.6) for b in (0, 1, 2, 3, 28, 29, 30) for s in (0, 3)],
    horns=[("G3:6 D4:5 -:1", 2), ("D4:6 G3:5 -:1", 10), ("G3:3 A3:3 G3:5 -:1", 28)],
    harps=[(WHALE, 4), (WHALE, 20)], drums=whale)


def seer(b):          # провидица: горловое пение и круговой наигрыш струн
    big = ((0, 1), (1.5, .7)) + (((3, .55),) if b >= 4 else ())
    mid = () if b < 2 else ((2, .8), (3.5, .55)) + (((1, .5), (2.5, .4)) if b >= 6 else ()) + (((.5, .4), (3.25, .4)) if b >= 12 else ())
    return big, mid + (ROLL if b in (11, 17, 23) else ()), 8 if b >= 6 else 0


RING = "F#3:.5 F#3:.5 A3:.5 F#3:.5 C#4:1 B3:.5 A3:.5"
SEER_G, SEER_E = "G3:3 F#3:1 D3:2 B2:2", "E3:3 G3:1 F#3:2 E3:2"
SONGS["6-seer"] = dict(
    bar=148800, bars=24, throat="F#2", roots="F#2 F#2 F#2 G2 F#2 E2 F#2 F#2 F#2 G2 E2 F#2",
    chants=[(SEER_G, 6, VOW_O, 8), (SEER_E, 10, VOW_O, 8), (SEER_G, 18, VOW_A, 12),
            (SEER_E + " F#3:3 E3:1 F#3:3 -:1", 20, VOW_A, 12)],
    growls=[(b, s, d) for b in (0, 1, 2, 3, 4, 5, 8, 9, 12, 13, 14, 15, 16, 17, 22, 23)
            for s, d in ((0, 1.4), (1.5, .45), (2, 1.9))],
    horns=[("F#3:4 C#4:3 -:1", 16)], harps=[(RING, b) for b in (4, 5, 8, 9, 12, 13, 14, 15, 16, 17, 22, 23)],
    drums=seer, levels=dict(throat=-20, harp=-29))


def berserk(b):       # берсерк: быстрый натиск, почти без передышки
    if b < 2: return ((0, 1), (1, .6), (2, .9), (3, .7)), (), 0
    big = ((0, 1), (.5, .55), (1.5, .75), (2, .9), (3, .6))
    mid = ((1, .85), (2.5, .5), (3, .8), (3.5, .6)) + (((.75, .4), (1.75, .45), (2.75, .45), (3.75, .5)) if b >= 12 else ())
    return big, mid + (ROLL if b % 4 == 3 else ()), 8 if b >= 4 else 0


BERSERK = ("B2:1 B2:1 D3:1 E3:1 F#3:2 D3:2 G3:1.5 F#3:.5 E3:1 D3:1 E3:2 D3:2 "
           "E3:1.5 D3:.5 C#3:1 E3:1 A3:2 E3:2 F#3:1 E3:1 D3:1 C#3:1 B2:3 -:1")
SONGS["7-berserk"] = dict(
    bar=115200, bars=28, throat="B1", roots="B1 B1 B1 G1 A1 B1 B1 B1 B1 G1 A1 B1 B1 B1",
    chants=[(BERSERK, 4, VOW_O, 8), (BERSERK, 16, VOW_A, 12)],
    growls=[(b, s, d) for b in (0, 1, 2, 3, 12, 13, 14, 15, 24, 25, 26) for s, d in ((0, .9), (1, .9), (2, 1.8))],
    horns=[("B2:4 F#3:3 -:1", 2), ("B3:3 A3:1 F#3:4", 14), ("F#3:4 B2:3 -:1", 26)],
    shouts=[(b, s) for b in (12, 13, 24, 25) for s in (1, 3)] + [(b, 3) for b in (3, 11, 15, 23, 27)], drums=berserk)


def ravens(b):        # вороны: хору отвечают струны
    big = ((0, 1), (2.5, .7)) + (((1.5, .5),) if b >= 12 else ())
    mid = () if b < 2 else ((1, .5), (3, .75)) + (((.5, .35), (2, .45), (3.5, .5)) if b >= 12 else ())
    return big, mid + (ROLL if b in (11, 19) else ()), 8 if b >= 4 else 0


RAVENS = ("F3:3 Ab3:1 G3:2 F3:2 C3:2 Eb3:2 Ab3:3 G3:1 G3:3 F3:1 Eb3:2 Bb2:2 C3:2 Eb3:2 F3:3 -:1")
SONGS["8-ravens"] = dict(
    bar=168000, bars=20, throat="F2", roots="F2 F2 F2 Ab1 Eb2 F2 F2 Ab1 Eb2 F2",
    chants=[(RAVENS, 4, VOW_O, 8), (RAVENS, 12, VOW_A, 12)],
    growls=[(b, 0, 3) for b in (0, 2)] + [(11, 3, 1), (19, 3, 1)],
    horns=[("C4:3 Ab3:1 F3:3 -:1", 10), ("F3:4 C4:3 -:1", 18)],
    harps=[("F3:.5 G3:.5 Ab3:1 C4:1 Ab3:1 G3:1 Eb3:1 F3:2", b) for b in (0, 2, 10, 18)], drums=ravens)


def frost(b):         # мороз: медленная, на три четверти
    big = ((0, 1),) + (((1.5, .45),) if b >= 12 else ())
    mid = () if b < 4 else ((1, .45), (2, .6)) + (((2.5, .5),) if b % 2 else ())
    return big, mid, 6 if b >= 12 else 0


FROST = "C#3:2 E3:1 F#3:2 E3:1 C#3:2 B2:1 A2:3 E3:2 F#3:1 Ab3:2 F#3:1 F#3:2 Eb3:1 B2:3"
SONGS["9-frost"] = dict(
    bar=134400, bars=24, beats=3, throat="C#2", roots="C#2 C#2 C#2 A1 E2 B1 C#2 A1 E2 B1 C#2 C#2",
    chants=[(FROST, 4, VOW_O, 8), (FROST, 12, VOW_A, 12), ("E3:2 Eb3:1 C#3:2 -:1", 20, VOW_O, 8)],
    growls=[(b, 0, 2.6) for b in (0, 1, 2, 3, 22, 23)],
    horns=[("C#3:3 Ab3:2 -:1", 2), ("Ab3:3 E3:1 C#3:1 -:1", 22)],
    harps=[("C#4:1 B3:1 Ab3:1 E3:2 -:1", 0), ("C#4:1 B3:1 Ab3:1 E3:2 -:1", 20), (FROST, 12)], drums=frost)


def longship(b):      # драккар: ровный походный марш
    big = ((0, 1), (1, .5), (2, .9), (3, .5))
    mid = () if b < 2 else ((1, .6), (1.5, .4), (3, .8)) + (((.5, .35), (2.5, .45), (3.5, .5)) if b >= 12 else ())
    return big, mid + (ROLL if b % 8 == 3 else ()), 8 if b >= 4 else 0


LONGSHIP = ("Bb2:1 C#3:1 F3:2 Eb3:1 C#3:1 Bb2:2 C#3:1.5 Eb3:.5 F#3:2 F3:1 Eb3:1 C#3:2 "
            "Eb3:1.5 F3:.5 Ab3:2 F3:1 Eb3:1 C3:2 C#3:1 C3:1 Bb2:1 Ab2:1 Bb2:3 -:1")
SONGS["10-longship"] = dict(
    bar=134400, bars=24, throat="Bb1", roots="Bb1 Bb1 Bb1 F#2 Ab1 Bb1 Bb1 F#2 Ab1 Bb1 Bb1 Bb1",
    chants=[(LONGSHIP, 4, VOW_O, 8), (LONGSHIP, 12, VOW_A, 12)],
    growls=[(b, s, 1.7) for b in (0, 1, 2, 3, 20, 21) for s in (0, 2)],
    horns=[("Bb2:4 F3:3 -:1", 2), ("F3:3 Eb3:1 F3:4 Bb3:4 F3:3 -:1", 20)],
    shouts=[(b, 3) for b in (3, 11, 19, 23)], drums=longship)


def ragnarok(b):      # гибель богов: медленная и самая тяжёлая
    big = ((0, 1), (.25, .5), (2, .95)) + (((2.75, .5), (3.5, .6)) if b >= 4 else ())
    mid = () if b < 4 else ((1, .7), (3, .85)) + (((1.5, .45), (1.75, .5), (2.5, .5)) if b >= 10 else ())
    return big, mid + (ROLL if b in (3, 7, 11, 15, 17) else ()), 0


SONGS["11-ragnarok"] = dict(
    bar=187200, bars=18, throat="G1", roots="G1 G1 G1 Ab1 Eb2 G1 Ab1 F2 G1",
    chants=[("G2:2 Bb2:1 C3:1 D3:3 C3:1 Eb3:3 D3:1 C3:2 Ab2:2", 4, VOW_O, 8),
            ("G3:3 F3:1 Eb3:2 Bb2:2 D3:2 C3:1 Bb2:1 G2:3 -:1", 8, VOW_A, 12),
            ("Ab3:3 G3:1 Eb3:2 C3:2 F3:2 Ab3:1 G3:1 F3:2 C3:2 D3:1 C3:1 Bb2:1 Ab2:1 G2:3 -:1", 12, VOW_A, 14)],
    growls=[(b, s, 1.8) for b in (0, 1, 2, 3, 10, 11, 17) for s in (0, 2)],
    horns=[("G2:4 D3:3 -:1", 0), ("G3:4 D3:3 -:1", 2), ("D3:4 G3:3 -:1", 10), ("G3:4 G2:3 -:1", 16)],
    shouts=[(b, 3) for b in (3, 11, 15)], drums=ragnarok)

# «Бесконечная сага»: песни без начала и конца. Плотность одна и та же от края до края, голоса сменяются
# по кругу, последние такты подводят к первым. Раз в два такта все вместе переводят дыхание перед ударом —
# и на стыке тоже, поэтому пауза проигрывателя между концом и началом похожа на любой другой вдох.
SAGA = {}


def saga(name, bar, throat, roots, a, b, plan, big, mid, fill, ticks=8, beats=4, growl=((0, 1.5), (2, 1.5))):
    """plan — кто ведёт каждые четыре такта: o, a — хор, h — рог, s — струны; строчная — напев a, ЗАГЛАВНАЯ — b."""
    lines, slots = {False: a, True: b}, list(enumerate(plan))
    up = " ".join
    high = {k: re.sub(r"(\d):", lambda m: "%d:" % (int(m[1]) + 1), line) for k, line in lines.items()}
    SAGA[name] = dict(
        album="saga", breath=2, bar=bar, bars=4 * len(plan), beats=beats, throat=throat,
        roots=up(roots[c.isupper()] for _, c in slots),
        chants=[(lines[c.isupper()], 4 * i, VOW_O if c in "oO" else VOW_A, 10) for i, c in slots if c in "oOaA"],
        horns=[(lines[c.isupper()], 4 * i) for i, c in slots if c in "hH"],
        harps=[(high[c.isupper()], 4 * i) for i, c in slots if c in "sS"],
        # Горло — где молчит хор, и подхватывает в конце каждой фразы.
        growls=[(4 * i + k, s, d) for i, c in slots for k in range(4) if c in "hHsS" or k == 3 for s, d in growl],
        drums=lambda n: (big, mid + (fill if n % 4 == 3 else ()), ticks))


saga("1-fjord", 158400, "D2", ("D2 C2", "Bb1 D2"),
     "D3:2 F3:1 G3:1 A3:3 G3:1 F3:2 G3:1 F3:1 D3:4", "F3:2 G3:1 A3:1 C4:2 A3:2 G3:2 F3:1 E3:1 D3:4", "oHsAhOsAhOS",
     ((0, 1), (2, .85), (3.5, .5)), ((1, .6), (2.5, .45), (3, .8)), ROLL)
saga("2-runes", 144000, "E2", ("E2 D2", "C2 E2"),
     "E3:1.5 G3:.5 B3:2 A3:1 G3:1 E3:2 D3:1.5 E3:.5 G3:2 E3:4", "G3:2 A3:1 B3:1 D4:2 B3:2 A3:1 G3:1 F#3:2 E3:4", "aSoHaOsHoAhS",
     ((0, 1), (1.5, .6), (2, .9)), ((1, .75), (3, .85), (3.5, .45)), ROLL)
saga("3-wolves", 129600, "C2", ("C2 Bb1", "Ab1 C2"),
     "C3:1 Eb3:1 G3:2 F3:1 Eb3:1 F3:2 Eb3:1 D3:1 Bb2:2 C3:4", "G3:1 Ab3:1 G3:2 F3:1 Eb3:1 D3:2 Eb3:2 F3:1 D3:1 C3:4", "hAoSaHOsAhoS",
     ((0, 1), (.75, .55), (2, .9), (2.75, .5)), ((1, .8), (3, .9), (3.5, .5)), ROLL, growl=((0, .7), (1, .7), (2, 1.8)))
saga("4-north-wind", 96000, "G1", ("G2 F2", "Bb1 G2"),
     "G3:3 Bb3:2 A3:1 G3:3 F3:3 D3:2 F3:1 A3:2 F3:1 G3:6", "D4:3 C4:2 Bb3:1 A3:3 G3:3 F3:2 G3:1 A3:2 F3:1 G3:6", "oSaHoAsHaOhSoA",
     ((0, 1), (3, .8)), ((2, .5), (5, .7), (3.5, .3)), ((4, .6), (4.5, .7), (5.5, .8)), 6, 6, ((0, 2.6), (3, 2.6)))
saga("5-forge", 120000, "E2", ("E2 F2", "D2 E2"),
     "E3:1 E3:1 G3:1 E3:1 F3:2 E3:2 D3:1 D3:1 F3:1 D3:1 E3:4", "B3:1 B3:1 A3:1 G3:1 A3:2 F3:2 G3:1 F3:1 D3:2 E3:4", "aHoAsOaHSoAh",
     ((0, 1), (1.5, .7), (2.5, .85)), ((1, .9), (3, .95), (3.75, .5), (2, .4)), ROLL)
saga("6-storm", 115200, "D2", ("D2 Bb1", "C2 D2"),
     "A3:1.5 G3:.5 F3:1 G3:1 A3:2 D3:2 F3:1.5 E3:.5 D3:1 C3:1 D3:4", "D4:1.5 C4:.5 A3:1 G3:1 A3:2 F3:2 G3:1 E3:1 C3:2 D3:4", "AohSaOHsaOhS",
     ((0, 1), (.5, .5), (1.5, .75), (2.5, .85)), ((1, .8), (3, .9), (2.25, .4), (3.5, .55)), ROLL)
saga("7-long-night", 177600, "A1", ("A1 F2", "G1 A1"),
     "A2:2 C3:1 D3:1 E3:3 D3:1 C3:2 B2:1 G2:1 A2:4", "E3:2 G3:1 E3:1 A3:3 G3:1 E3:2 D3:1 B2:1 A2:4", "oShOsaHoSA",
     ((0, 1), (.5, .5), (2, .8)), ((3, .5), (1.5, .3), (3.5, .45)), ((3.25, .4), (3.75, .55)), 4, growl=((0, 3.6),))
saga("8-valkyries", 136800, "F#2", ("F#2 E2", "D2 F#2"),
     "F#3:1 A3:1 C#4:2 B3:1 A3:1 B3:2 A3:1 G#3:1 E3:2 F#3:4", "C#4:2 D4:1 C#4:1 B3:2 A3:2 F#3:1 A3:1 G#3:2 F#3:4", "OhSAoHsaOhSa",
     ((0, 1), (2, .9), (3.5, .5)), ((.75, .5), (1, .8), (2.75, .5), (3, .85)), ROLL)
saga("9-world-tree", 100800, "D2", ("D2 G2", "C2 D2"),
     "D3:2 E3:1 G3:3 A3:2 G3:1 E3:3 D3:2 C3:1 E3:2 C3:1 D3:6", "A3:2 B3:1 A3:3 G3:2 E3:1 G3:3 E3:2 D3:1 C3:2 E3:1 D3:6", "sOaHSoAhsOAH",
     ((0, 1), (3, .75), (5, .4)), ((1.5, .4), (2, .55), (4, .5), (4.5, .4)), ((5, .7), (5.5, .8)), 6, 6, ((0, 2.6), (3, 2.6)))
saga("10-last-ship", 163200, "C2", ("C2 Ab1", "Bb1 C2"),
     "G3:2 Eb3:1 F3:1 G3:2 C3:2 Ab3:1 G3:1 F3:1 D3:1 C3:4", "C4:2 Bb3:1 G3:1 Ab3:2 F3:2 G3:1 F3:1 D3:2 C3:4", "OhasOAhSoAH",
     ((0, 1), (1.5, .5), (2, .85)), ((1, .5), (3, .8), (3.5, .5)), ROLL, 4)

# «Набег»: те же низы, но быстро. Вместо тянущегося гула — рубленый рифф, барабан на каждую долю, удары короче,
# остальное чуть приседает под каждый большой удар; вдох — раз в восемь тактов.
RAID = {}
MINOR, PHRYGIAN, DORIAN = (0, 2, 3, 5, 7, 8, 10), (0, 1, 3, 5, 7, 8, 10), (0, 2, 3, 5, 7, 9, 10)


def raid(name, bpm, throat, roots, a, b, plan, riff, turn, big, mid, scale=MINOR, beats=4, growl=((0, .9), (1.5, .5), (2, 1.8)), voices=10):
    """plan — как у saga, ещё: r — один рифф с горлом, b — провал: барабаны почти молчат и раскатом зовут назад.
    riff — удары баса на такт, (доля, ступень от корня, сила); turn — такой же для каждого четвёртого такта."""
    lines, slots = {False: a, True: b}, list(enumerate(plan))
    per_minute = bpm * (1 if beats == 4 else 3)      # на шесть восьмых bpm — четверти с точкой
    fill = ROLL if beats == 4 else ((4, .6), (4.5, .7), (5, .8), (5.5, .9))

    def drums(n):
        lead, last = plan[n // 4], n % 4 == 3
        if lead == "b":
            return ((0, 1),) + (((beats / 2, .7),) if n % 4 > 1 else ()), fill if last else (), 2 * beats if n % 4 > 1 else 0
        return big, mid + (fill if last else ()), 2 * beats if lead in "aAoOhH" else beats

    RAID[name] = dict(
        album="raid", breath=8, tight=.55, pump=.4, drive=2.3, scale=scale, bar=round(44100 * 60 / per_minute) * beats, bars=4 * len(plan), beats=beats,
        throat=throat, roots=" ".join(roots[c.isupper()] for _, c in slots), levels=dict(sub=-25, harp=-32, throat=-24, choir=-23, horn=-26),
        riff=lambda n: tuple((s, d, v * (.75 if plan[n // 4] == "b" else 1)) for s, d, v in (turn if n % 4 == 3 else riff)),
        chants=[(lines[c.isupper()], 4 * i, VOW_O if c in "oO" else VOW_A, voices) for i, c in slots if c in "oOaA"],
        horns=[(lines[c.isupper()], 4 * i) for i, c in slots if c in "hH"],
        harps=[(re.sub(r"(\d):", lambda m: "%d:" % (int(m[1]) + 1), lines[c.isupper()]), 4 * i) for i, c in slots if c in "sS"],
        growls=[(4 * i + k, s, d) for i, c in slots for k in range(4) if c in "rb" or c in "hHsS" and k % 2 or k == 3 for s, d in growl],
        shouts=[(4 * i + 3, beats - 1) for i, c in slots if c in "aArb"] + [(4 * i + k, 0) for i, c in slots if c == "r" for k in (0, 2)],
        drums=drums)


def gallop(*steps):    # раз-и-раз: доля и две шестнадцатые после неё
    return tuple(x for q, d in enumerate(steps) for x in ((q, d, 1), (q + .5, d, .6), (q + .75, d, .7)))
def eighths(*steps):
    return tuple((q / 2, d, 1 if q % 2 == 0 else .7) for q, d in enumerate(steps) if d is not None)


FLOOR = ((0, 1), (1, .8), (2, .95), (3, .8))
raid("1-charge", 140, "D2", ("D2 Bb1", "F2 C2"),
     "D3:2 A3:2 G3:1 F3:1 E3:2 F3:2 D3:2 C3:1 E3:1 D3:2", "F3:2 A3:2 C4:3 A3:1 G3:2 E3:2 C3:2 E3:2", "roahOAsbroAHoaOA",
     eighths(0, 0, 7, 0, 0, 7, 6, 4), eighths(0, 0, 7, 0, 4, 4, 6, 7), FLOOR, ((1, .8), (3, .9), (2.5, .4), (3.5, .5)))
raid("2-hooves", 150, "E2", ("E2 F2", "G2 D2"),
     "E3:1 E3:1 G3:2 F3:1 E3:1 D3:2 F3:2 A3:2 G3:1 F3:1 E3:2", "G3:2 B3:2 D4:2 B3:1 A3:1 A3:2 F3:2 G3:1 F3:1 D3:2", "rhoAsOabrHaOsoAO",
     gallop(0, 0, 0, 0), gallop(0, 0, 4, 2), FLOOR, ((.5, .4), (.75, .5), (1, .8), (2.5, .4), (2.75, .5), (3, .9)), PHRYGIAN)
raid("3-axes", 132, "C2", ("C2 Ab1", "Eb2 Bb1"),
     "C3:1 G3:1 G3:2 F3:1 Eb3:1 D3:2 Eb3:1 C3:1 Ab2:2 C3:4", "Eb3:2 G3:2 Bb3:2 G3:2 F3:1 G3:1 F3:1 D3:1 Bb2:4", "raoSAhObraHsoAOA",
     eighths(0, None, 0, 7, None, 0, 4, 6), eighths(0, None, 0, 7, 6, 4, 2, 1), ((0, 1), (1, .7), (1.5, .6), (2, .95), (3, .75)),
     ((1, .9), (3, .95), (3.75, .5)))
raid("4-chase", 160, "A1", ("A1 F2", "C2 G2"),
     "A2:2 E3:2 D3:1 C3:1 B2:2 C3:2 F3:2 E3:1 D3:1 C3:2", "C3:2 E3:2 G3:3 E3:1 D3:2 G3:2 F3:1 E3:1 D3:2", "rsohAObSraoHAsOA",
     eighths(0, 0, 0, 7, 0, 0, 4, 6), eighths(0, 0, 7, 6, 4, 2, 4, 6), FLOOR, ((1, .85), (3, .9), (1.75, .4), (3.5, .5)))
raid("5-thunder", 144, "F#2", ("F#2 D2", "A1 E2"),
     "F#3:3 E3:1 C#3:2 F#3:2 A3:2 F#3:2 E3:1 D3:1 F#3:2", "C#4:3 B3:1 A3:2 C#4:2 B3:2 G#3:2 E3:2 G#3:2", "rraohOArbAsoHAOa",
     eighths(0, None, None, 0, 0, None, 7, None), eighths(0, None, 0, None, 4, 4, 6, 6),
     ((0, 1), (.75, .6), (1, .7), (2, .95), (2.75, .6), (3, .8)), ((.5, .5), (1, .8), (1.5, .55), (2.25, .45), (2.5, .5), (3, .9), (3.5, .6)))
raid("6-fire-ships", 136, "G1", ("G1 Eb2", "Bb1 F2"),
     "G2:2 D3:2 Bb2:1 C3:1 D3:2 Eb3:2 D3:1 C3:1 Bb2:2 G2:2", "D3:2 F3:2 Bb3:2 A3:1 F3:1 C3:2 F3:2 A3:1 G3:1 F3:2", "roAhsaObrAoHOasA",
     gallop(0, 0, 4, 0), gallop(0, 4, 6, 7), FLOOR, ((1, .85), (3, .9), (.75, .4), (2.75, .45)))
raid("7-squall", 104, "D2", ("D2 C2", "G2 F2"),
     "D3:3 F3:2 G3:1 A3:3 G3:2 F3:1 E3:3 C3:2 E3:1 D3:6", "G3:3 B3:2 A3:1 G3:3 D3:3 F3:2 G3:1 A3:2 C4:1 A3:6", "rohASarboHAOsAoA",
     ((0, 0, 1), (1, 0, .6), (2, 0, .7), (3, 0, .95), (4, 4, .6), (5, 6, .7)), ((0, 0, 1), (1, 2, .6), (2, 4, .7), (3, 7, .95), (4, 6, .7), (5, 4, .7)),
     ((0, 1), (3, .9)), ((2, .5), (3, .8), (5, .6), (4.5, .35)), DORIAN, 6, ((0, 1.4), (3, 2.6)))
raid("8-breakthrough", 165, "B1", ("B1 G2", "D2 A1"),
     "B2:2 F#3:2 E3:1 D3:1 C#3:2 D3:2 G3:2 F#3:1 E3:1 D3:2", "F#3:2 A3:2 D4:3 A3:1 A3:2 E3:2 C#3:2 E3:2", "raohAOsbrOAHoasA",
     gallop(0, 0, 0, 4), eighths(0, 7, 6, 7, 4, 6, 2, 4), FLOOR, ((1, .85), (3, .9), (.5, .35), (2.5, .4), (3.5, .5)))

NAME = sys.argv[1]
SONG = {**SONGS, **SAGA, **RAID}[NAME]
SR = 44100
BARLEN, BARS, BEATS = SONG["bar"], SONG["bars"], SONG.get("beats", 4)
BEAT = BARLEN // BEATS
assert BARLEN % BEATS == 0 and len(SONG["roots"].split()) * 2 == BARS
for _line in [c[0] for c in SONG["chants"]] + [h[0] for h in SONG["horns"] + SONG.get("harps", [])]:
    assert sum(float(x.split(":")[1]) for x in _line.split()) % BEATS == 0, _line
N = BARS * BARLEN
rng = np.random.RandomState(8)
IDX = dict({"C#": 1, "Eb": 3, "F#": 6, "G#": 8, "Ab": 8}, C=0, D=2, E=4, F=5, G=7, A=9, Bb=10, B=11)
def hz(n): return 440 * 2 ** ((12 * (int(n[-1]) + 1) + IDX[n[:-1]] - 69) / 12)
def put(buf, pos, x):
    buf[(int(pos) + np.arange(len(x))) % N] += x
def env(n, a, r):
    e = np.ones(n); a = min(int(a * SR), n // 2); r = min(int(r * SR), n // 2)
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    e[n - r:] = np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return e
def band(x, lo, hi):       # мягкий полосовой фильтр по кругу
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(F / np.sqrt(1 + (f / hi) ** 6) * (1 - 1 / (1 + (f / max(lo, 1)) ** 4)), len(x))
def tones(freq, n, amps):
    ph = 2 * np.pi * np.cumsum(np.broadcast_to(freq, n)) / SR + rng.rand() * 6.28
    return sum(a * np.sin(k * ph) for k, a in amps if a > 1e-4)
stem = lambda: np.zeros((2, N), np.float32)
sub, harp, throat, choir, horn, big, mid, stick, wind, riff = (stem() for _ in range(10))
def both(buf, pos, x, l=1, r=1):
    put(buf[0], pos, x * l); put(buf[1], pos, x * r)

# низкий гул: корень по два такта, стыки внахлёст
for i, root in enumerate(SONG["roots"].split()):
    n = 2 * BARLEN + int(1.2 * SR); f = hz(root); pos = i * 2 * BARLEN
    both(sub, pos, tones(f / 2, n, [(1, .55), (2, 1), (3, .25), (4, .3), (6, .1)]) * env(n, .6, 1.2))
    # тагельхарпа: смычковые струны, тон и квинта, смычок ведут на каждую половину такта
    for h in range(4):
        m = BARLEN // 2 + int(.25 * SR); t = np.arange(m) / SR
        for ratio, v in ((1, 1), (1.5, .6), (2, .5)):
            for side in (0, 1):
                g = f * ratio * 2 ** (rng.uniform(-8, 8) / 1200) * (1 + .002 * np.sin(2 * np.pi * 5 * t))
                am = [(k, (1 / k) * (1 + 1.5 * np.exp(-((k * f * ratio - 520) / 200) ** 2)) / (1 + (k * f * ratio / 1300) ** 4)) for k in range(1, 26)]
                e = env(m, .12, .3) * (.65 + .35 * np.exp(-t / .5))
                put(harp[side], pos + h * BARLEN // 2, tones(g, m, am) * e * v)

# рифф «Набега»: короткие удары смычком по низкой струне с лёгким перегрузом, ступени — по ладу песни
def chop(bar, s, step, v):
    root = SONG["roots"].split()[bar // 2]
    key, low = IDX[SONG["throat"][:-1]], IDX[root[:-1]]
    degree = SONG["scale"].index((low - key) % 12) + step
    semis = SONG["scale"][degree % 7] + 12 * (degree // 7) - (low - key) % 12
    f = hz(root) * 2 ** (semis / 12); n = int(.42 * BEAT * (1 if BEATS == 4 else 2) + .05 * SR); t = np.arange(n) / SR
    for side in (0, 1):
        g = f * 2 ** (rng.uniform(-7, 7) / 1200) * (1 + .02 * np.exp(-t / .02))
        x = tones(g / 2, n, [(1, .35), (2, 1)] + [(2 * k, (.8 / k) * (1 + 1.2 * np.exp(-((k * f - 480) / 200) ** 2)) / (1 + (k * f / 1100) ** 4)) for k in range(2, 16)])
        put(riff[side], bar * BARLEN + s * BEAT, np.tanh(1.6 * x * (.45 + .55 * np.exp(-t / .07))) * env(n, .004, .05) * v)
for bar in range(BARS if "riff" in SONG else 0):
    for hit in SONG["riff"](bar): chop(bar, *hit)

def formant(f, F):
    return sum(g / (1 + ((f - c) / w) ** 2) for c, w, g in F)
def sing(line, bar, vow, voices=8):
    pos = bar * BARLEN
    for tok in line.split():
        note, d = tok.split(":"); d = float(d)
        if note != "-":
            n = int(d * BEAT + .25 * SR); t = np.arange(n) / SR
            for v in range(voices):
                low = .5 if v % 4 == 3 else 1          # каждый четвёртый — октавой ниже
                f0 = hz(note) * low * 2 ** (rng.uniform(-13, 13) / 1200)
                w = (1 + .004 * np.clip(t - .3, 0, 1) * np.sin(2 * np.pi * rng.uniform(4.2, 5.2) * t + rng.rand() * 6)) * 2 ** (-1 / 12 * np.exp(-t / .08))
                x = tones(f0 * w, n, [(k, formant(k * f0, vow) / k ** .3) for k in range(1, int(3600 / f0))])
                x *= env(n, .10, .3) * (.7 + .3 * np.exp(-t / .4)); p = .1 + .8 * v / (voices - 1); off = rng.randint(0, 1300)
                put(choir[0], pos + off, x * np.cos(p * np.pi / 2)); put(choir[1], pos + off, x * np.sin(p * np.pi / 2))
        pos += d * BEAT
for c in SONG["chants"]: sing(*c)

# горловое пение: ре большой октавы с хрипом на октаву ниже, гласная ползёт
THROAT = hz(SONG["throat"]) / 2
def growl(pos, d):
    g0 = round(THROAT, 1)
    n = int(d * BEAT + .15 * SR); t = np.arange(n) / SR; T = t[-1]
    for side in (0, 1):
        f0 = THROAT * 2 ** (rng.uniform(-10, 10) / 1200) * (1 + .006 * band(rng.randn(n), 1, 12) * 8)
        ph = 2 * np.pi * np.cumsum(f0) / SR; c = 420 + 420 * np.sin(np.pi * t / T)
        x = np.zeros(n)
        for k in range(1, 50):
            a = (1 if k % 2 == 0 else .55) / k ** .25
            x += a * np.sin(k * ph) * (1 / (1 + ((k * g0 - c) / 90) ** 2) + .35 / (1 + ((k * g0 - 220) / 90) ** 2))
        put(throat[side], pos, x * env(n, .07, .2))
for b, s, d in SONG["growls"]: growl(b * BARLEN + s * BEAT, d)

# рог
def blow(line, bar):
    pos = bar * BARLEN
    for tok in line.split():
        note, d = tok.split(":"); d = float(d)
        if note != "-":
            n = int(d * BEAT + .3 * SR); t = np.arange(n) / SR
            f = hz(note) * 2 ** (-1.5 / 12 * np.exp(-t / .09)); ph = 2 * np.pi * np.cumsum(f) / SR
            br = .35 + .65 * np.sin(np.pi * np.minimum(1, t / t[-1]))     # громче — ярче
            x = sum(np.sin(k * ph) / k ** .6 * br ** (1 + k * .35) for k in range(1, 14)) * env(n, .15, .4)
            both(horn, pos, x, .6, .9)
        pos += d * BEAT
for h in SONG["horns"]: blow(*h)

# наигрыш струн
def bow(line, bar):
    pos = bar * BARLEN
    for tok in line.split():
        note, d = tok.split(":"); d = float(d)
        if note != "-":
            n = int(d * BEAT + .12 * SR); t = np.arange(n) / SR; f = hz(note)
            am = [(k, (1 / k) * (1 + 1.5 * np.exp(-((k * f - 620) / 220) ** 2)) / (1 + (k * f / 1700) ** 4)) for k in range(1, 16)]
            for side in (0, 1):
                w = f * 2 ** (rng.uniform(-6, 6) / 1200) * (1 + .003 * np.sin(2 * np.pi * 5.2 * t))
                put(harp[side], pos, tones(w, n, am) * env(n, .05, .15) * (.6 + .4 * np.exp(-t / .25)) * 2.2)
        pos += d * BEAT
for h in SONG.get("harps", []): bow(*h)

# выкрики дружины
for b, s in SONG.get("shouts", []):
    n = int(.42 * SR); t = np.arange(n) / SR
    for v in range(12):
        f0 = THROAT * 4 * rng.uniform(1.1, 1.9); w = 2 ** (-6 / 12 * t / t[-1])
        x = tones(f0 * w, n, [(k, formant(k * f0, VOW_A) / k ** .2) for k in range(1, int(3600 / f0))]) * env(n, .03, .25)
        p = v / 11; both(choir, b * BARLEN + s * BEAT + rng.randint(0, 1800), x, np.cos(p * np.pi / 2), np.sin(p * np.pi / 2))

# барабаны: мембрана с негармоническими модами, каждый удар бьют трое не совсем вместе
def drum(f, dec, v, hit):
    m = int(1.6 * SR); t = np.arange(m) / SR; x = np.zeros(m)
    for r, a, q in ((1, 1, 1), (1.59, .5, .55), (2.14, .3, .4), (2.65, .18, .3)):
        x += a * np.sin(2 * np.pi * f * r * (t + .35 * .03 * (1 - np.exp(-t / .03))) + rng.rand()) * np.exp(-t / (dec * q))
    skin = band(rng.randn(m), 150, 1500); x += hit * skin / skin.std() * np.exp(-t / .018)
    return x * np.minimum(1, t / .0015) * v
def strike(buf, bar, s, v, f, dec, hit):
    for p in (.25, .5, .75):
        x = drum(f * rng.uniform(.97, 1.03), dec, v * rng.uniform(.85, 1), hit)
        both(buf, bar * BARLEN + s * BEAT + rng.randint(0, 700), x, np.cos(p * np.pi / 2), np.sin(p * np.pi / 2))
for bar in range(BARS):
    bigs, mids, ticks = SONG["drums"](bar)
    for s, v in bigs: strike(big, bar, s, v, 52, .42 * SONG.get("tight", 1), .35)
    for s, v in mids: strike(mid, bar, s, v, 84, .24 * SONG.get("tight", 1), .55)
    for q in range(ticks):
        m = int(.08 * SR); u = np.arange(m) / SR
        both(stick, bar * BARLEN + q * BEAT * BEATS / ticks + rng.randint(0, 300), band(rng.randn(m), 900, 2600) * np.exp(-u / .012) * (1 if q % 2 else .5), 1, .6)
gust = 1 + .8 * np.sin(2 * np.pi * 3 * np.arange(N) / N - 1.5)
for ch in (0, 1): wind[ch] = band(rng.randn(N), 200, 700) * gust

PARTS = dict(sub=(sub, -21, .03), harp=(harp, -27, .35), throat=(throat, -23, .4), choir=(choir, -21, .6), horn=(horn, -25, .8),
             big=(big, -16, .22), mid=(mid, -20, .3), riff=(riff, -17, .08), stick=(stick, -38, .4), wind=(wind, -38, .3))
m = int(5 * SR); u = np.arange(m) / SR
dry, send, hits = stem(), stem(), stem()
# вдох: к границе тише, после неё барабаны — за 8 мс, остальные — за 80
before, after, strike_in = np.ones(N), np.ones(N), np.ones(N)
if "breath" in SONG:
    LOW, k = 10 ** (-20 / 20), int(.35 * SR)
    for edge in range(0, N, SONG["breath"] * BARLEN):
        put(before, edge - k, (LOW - 1) * np.sin(np.linspace(0, np.pi / 2, k)) ** 2)
        for gain, sec in ((after, .08), (strike_in, .008)):
            r = int(sec * SR); gain[edge:edge + r] = LOW + (1 - LOW) * np.sin(np.linspace(0, np.pi / 2, r)) ** 2
if "pump" in SONG:
    duck, m1 = np.zeros(N), int(.3 * SR); fall = np.exp(-np.arange(m1) / SR / .09)
    for bar in range(BARS):
        for s, v in SONG["drums"](bar)[0]: put(duck, bar * BARLEN + s * BEAT, v * fall)
    dip = 1 - SONG["pump"] * np.minimum(duck, 1)
else: dip = 1
for name, (x, db, wet) in PARTS.items():
    if not x.any(): continue
    db = SONG.get("levels", {}).get(name, db)
    loud = np.abs(x).max(0) > .02 * np.abs(x).max()
    x *= 10 ** (db / 20) / np.sqrt((x[:, loud] ** 2).mean())
    print("%-6s пик %.2f" % (name, np.abs(x).max()))
    send += x * wet
    if name in ("big", "mid", "stick"): hits += x
    else: dry += x
mix = stem()
for ch in (0, 1):
    ir = band(rng.randn(m), 110, 2800) * np.exp(-u / .85) * np.minimum(1, u / .02)
    h = np.zeros(N); h[:m] = ir / np.sqrt((ir ** 2).sum())
    mix[ch] = (dry[ch] + .8 * np.fft.irfft(np.fft.rfft(send[ch]) * np.fft.rfft(h), N)) * before * after * dip + hits[ch] * before * strike_in
mix = np.tanh(mix / np.abs(mix).max() * SONG.get("drive", 1.8)); mix *= .84 / np.abs(mix).max()
P = np.abs(np.fft.rfft(mix.sum(0))) ** 2; fr = np.fft.rfftfreq(N, 1 / SR)
for lo, hi in ((20, 60), (60, 150), (150, 400), (400, 1500), (1500, 12000)):
    print("%5d-%5d Гц: %4.1f%%" % (lo, hi, 100 * P[(fr >= lo) & (fr < hi)].sum() / P.sum()))
print("стык цикла: %.4f, макс. шаг: %.4f, конечные: %s" % (np.abs(mix[:, 0] - mix[:, -1]).max(), np.abs(np.diff(mix)).max(), np.isfinite(mix).all()))
args = [a for a in sys.argv[2:] if a != "--wav"]
out = args[0] if args else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "build", "music", SONG.get("album", "vikings"))
os.makedirs(out, exist_ok=True)
base = os.path.join(out, NAME)
with wave.open(base + ".wav", "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((mix.T * 32767).astype("<i2").tobytes())
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", base + ".wav", "-b:a", "128k", base + ".mp3"], check=True)
if "--wav" not in sys.argv: os.remove(base + ".wav")
