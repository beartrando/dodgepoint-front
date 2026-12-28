#!/usr/bin/env python3
"""Иконка Shadow Commandos Zone (TASK-262): боец, его конус обзора и соперник, который спиной.

Запуск из services/front: python3 brand/shadowcommandoszone/generate.py
Пишет brand/shadowcommandoszone/android/res/... (оверлей ресурсов Android) и icon.png.
"""
import math
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.abspath(__file__))
SS = 4
FLOOR = (16, 30, 45)     # GamePalette.floor — и фон адаптивной иконки
DARK = (8, 14, 22)
LIGHT = (46, 82, 112)
WALL = (79, 195, 247)
PLAYER = (76, 175, 80)
ENEMY = (229, 57, 53)
STEEL = (224, 230, 234)
FACING = math.radians(-40)
HALF = math.radians(38)


def emblem(size: int, circle: bool) -> Image.Image:
    """circle — арена со стеной; иначе — передний план адаптивной иконки, всё в безопасной зоне."""
    s = size * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c, k = s / 2, s / 2 * (0.94 if circle else 0.6)

    def disc(x: float, y: float, r: float, color) -> None:
        d.ellipse((c + (x - r) * k, c + (y - r) * k, c + (x + r) * k, c + (y + r) * k), fill=color + (255,))

    def blade(x: float, y: float, r: float, angle: float) -> None:
        shape = [(0.9, -0.16), (1.75, -0.16), (2.05, 0), (1.75, 0.16), (0.9, 0.16)]
        cos, sin = math.cos(angle), math.sin(angle)
        d.polygon([(c + (x + (a * cos - b * sin) * r) * k, c + (y + (a * sin + b * cos) * r) * k) for a, b in shape], fill=STEEL + (255,))

    disc(0, 0, 1, WALL if circle else DARK)
    disc(0, 0, 0.93, DARK)
    me = (-0.42, 0.4)
    # Конус — до стены арены.
    cone = Image.new("L", (s, s), 0)
    ImageDraw.Draw(cone).polygon([(c + me[0] * k, c + me[1] * k)] + [
        (c + (me[0] + math.cos(FACING + HALF * i / 20) * 3) * k, c + (me[1] + math.sin(FACING + HALF * i / 20) * 3) * k) for i in range(-20, 21)], fill=255)
    arena = Image.new("L", (s, s), 0)
    ImageDraw.Draw(arena).ellipse((c - 0.93 * k, c - 0.93 * k, c + 0.93 * k, c + 0.93 * k), fill=255)
    img.paste(LIGHT + (255,), (0, 0), Image.composite(cone, Image.new("L", (s, s), 0), arena))
    blade(*me, 0.25, FACING + 0.35)
    disc(*me, 0.25, PLAYER)
    foe = (0.36, -0.26)
    blade(*foe, 0.22, FACING - 0.3)
    disc(*foe, 0.22, ENEMY)

    return img.resize((size, size), Image.LANCZOS)


def save(img: Image.Image, *parts: str) -> None:
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


for folder, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    save(emblem(int(48 * scale), True), "android", "res", f"mipmap-{folder}", "ic_launcher.png")
    save(emblem(int(108 * scale), False), "android", "res", f"drawable-{folder}", "ic_launcher_foreground.png")
save(emblem(512, True), "icon.png")
