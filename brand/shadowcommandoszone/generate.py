#!/usr/bin/env python3
"""Иконка Shadow Commandos Zone (TASK-262): боец, его конус обзора и соперник, который спиной.

Запуск из services/front: python3 brand/shadowcommandoszone/generate.py
Пишет в brand/shadowcommandoszone:
  android/res/...      — mipmap и адаптивная иконка (оверлей ресурсов Android)
  web/...              — иконки и favicon веба (оверлей web/)
  windows/app_icon.ico — значок программы под Windows
  icon.png             — иконка 1024 (сайт)
  play-icon-512.png    — значок для Google Play (512×512)
  feature-graphic.png  — баннер страницы в Google Play (1024×500)
  logo.png             — лого: иконка + надпись
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.abspath(__file__))
SS = 4
FLOOR = (16, 30, 45)     # GamePalette.floor — и фон адаптивной иконки
DARK = (8, 14, 22)
LIGHT = (46, 82, 112)
WALL = (79, 195, 247)
PLAYER = (76, 175, 80)
ENEMY = (229, 57, 53)
STEEL = (224, 230, 234)
HANDLE = (121, 85, 72)
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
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

    def fighter(x: float, y: float, r: float, facing: float, color) -> None:
        """Боец смотрит в facing; в правой руке — нож: рукоять в кулаке, клинок вперёд."""
        cos, sin = math.cos(facing), math.sin(facing)
        hand = (0.62, 0.98)  # от центра бойца: вперёд, вправо — в радиусах

        def at(a: float, b: float) -> tuple:
            return c + (x + (a * cos - b * sin) * r) * k, c + (y + (a * sin + b * cos) * r) * k

        def part(points, fill) -> None:
            d.polygon([at(hand[0] + a, hand[1] + b) for a, b in points], fill=fill + (255,))

        def ball(a: float, b: float, radius: float, fill) -> None:
            px, py = at(a, b)
            d.ellipse((px - radius * r * k, py - radius * r * k, px + radius * r * k, py + radius * r * k), fill=fill + (255,))

        disc(x, y, r, color)
        part([(-0.62, -0.13), (0.5, -0.13), (0.5, 0.13), (-0.62, 0.13)], HANDLE)
        part([(0.5, -0.17), (1.55, -0.17), (2.0, 0.17), (0.5, 0.17)], STEEL)
        part([(0.42, -0.3), (0.56, -0.3), (0.56, 0.3), (0.42, 0.3)], HANDLE)
        ball(*hand, 0.42, DARK)
        ball(*hand, 0.34, color)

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
    fighter(*me, 0.25, FACING, PLAYER)
    foe = (0.14, -0.24)
    fighter(*foe, 0.22, FACING - 0.3, ENEMY)

    return img.resize((size, size), Image.LANCZOS)


def save(img: Image.Image, *parts: str) -> None:
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


for folder, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    save(emblem(int(48 * scale), True), "android", "res", f"mipmap-{folder}", "ic_launcher.png")
    save(emblem(int(108 * scale), False), "android", "res", f"drawable-{folder}", "ic_launcher_foreground.png")


def square(size: int, share: float = 0.92) -> Image.Image:
    """Арена на полу во весь квадрат; share — её доля стороны (для maskable — внутри безопасного круга)."""
    img = Image.new("RGBA", (size, size), FLOOR + (255,))
    inner = round(size * share)
    img.alpha_composite(emblem(inner, True), ((size - inner) // 2, (size - inner) // 2))
    return img


def lettering(img: Image.Image, x: int, y: int, size: int) -> None:
    d = ImageDraw.Draw(img)
    for i, (word, color) in enumerate((("SHADOW", STEEL), ("COMMANDOS", STEEL), ("ZONE", WALL))):
        d.text((x, y + round(i * size * 1.25)), word, font=ImageFont.truetype(FONT, size), fill=color)


def logo() -> Image.Image:
    img = Image.new("RGBA", (1600, 560), (0, 0, 0, 0))
    img.alpha_composite(emblem(512, True), (24, 24))
    lettering(img, 590, 60, 124)
    return img


def feature() -> Image.Image:
    img = Image.new("RGBA", (1024, 500), FLOOR + (255,))
    img.alpha_composite(emblem(420, True), (40, 40))
    lettering(img, 490, 132, 62)
    return img.convert("RGB")


save(square(1024), "icon.png")
save(square(512), "play-icon-512.png")
save(logo(), "logo.png")
save(feature(), "feature-graphic.png")
for size in (192, 512):
    save(emblem(size, True), "web", "icons", f"Icon-{size}.png")
    save(square(size, 0.78), "web", "icons", f"Icon-maskable-{size}.png")
save(emblem(64, True), "web", "favicon.png")
os.makedirs(os.path.join(ROOT, "windows"), exist_ok=True)
emblem(256, True).save(os.path.join(ROOT, "windows", "app_icon.ico"), sizes=[(n, n) for n in (16, 32, 48, 64, 128, 256)])
