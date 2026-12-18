#!/usr/bin/env python3
"""Иконка и лого Spin Sword Arena (TASK-60): как на экране боя.

Запуск из services/front: python3 brand/spinswordarena/generate.py
Пишет:
  brand/spinswordarena/android/res/...  — mipmap и адаптивная иконка (оверлей ресурсов Android)
  brand/spinswordarena/web/...          — иконки и favicon веба (оверлей web/)
  brand/spinswordarena/icon.png         — иконка 1024 (сайт)
  brand/spinswordarena/play-icon-512.png — значок для Google Play (512×512)
  brand/spinswordarena/logo.png         — лого: иконка + надпись (сайт, стор)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.abspath(__file__))
SS = 4  # суперсэмплинг

# Цвета игрового экрана (game_palette.dart, entities_component.dart).
FLOOR = (16, 30, 45)        # GamePalette.floor
GRID = (26, 46, 68)         # GamePalette.grid
WALL = (79, 195, 247)       # GamePalette.wall
PLAYER = (76, 175, 80)      # GamePalette.player
ENEMY = (229, 57, 53)       # GamePalette.enemy
HEADING = (200, 230, 201)   # GamePalette.playerHeading
BLADE = (224, 242, 241)     # клинок целого меча
GUARD = (255, 201, 77)      # гарда
HANDLE = (176, 120, 82)      # рукоять (только на иконке)
ORBIT = GUARD
# Размеры как в бою (engine config): игрок 18, орбита мечей 45, меч 18.
PLAYER_R = 18
SWORD_ORBIT = 45
# На иконке мечи чуть дальше от игрока, чем в бою, — между гардой и кругом зазор.
ICON_SWORD_ORBIT = 62
SWORD_R = 18
SWORDS = 6
# Три «вентилятора»: игрок и два соперника по вершинам треугольника, ед от центра.
FANS = [(-math.pi / 2, PLAYER, 0.0), (math.pi / 6, ENEMY, 0.25), (5 * math.pi / 6, ENEMY, 0.5)]
FAN_SPREAD = 100


def emblem(size: int, background: str) -> Image.Image:
    """Три участника с мечами («вентиляторы») на полу арены, как на экране боя.

    background: "circle" — арена со стеной; "square" — пол во весь квадрат;
    "none" — прозрачный (передний план адаптивной иконки, фон — цвет пола).
    """
    s = size * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = s / 2
    # Масштаб объектов как в бою: участник с мечами (45 + 18·1.3) — 0,17 стороны.
    k = s * 0.36 / (80 + SWORD_ORBIT + SWORD_R * 1.3)

    if background != "none":
        step = 100 * k * 0.55
        floor = Image.new("RGBA", (s, s), FLOOR + (255,))
        fd = ImageDraw.Draw(floor)
        line = max(1, int(s * 0.004))
        v = c % step
        while v < s:
            fd.line([(v, 0), (v, s)], fill=GRID, width=line)
            fd.line([(0, v), (s, v)], fill=GRID, width=line)
            v += step
        if background == "circle":
            mask = Image.new("L", (s, s), 0)
            ImageDraw.Draw(mask).ellipse([0, 0, s - 1, s - 1], fill=255)
            img.paste(floor, (0, 0), mask)
            w = s * 0.035
            d.ellipse([w / 2, w / 2, s - w / 2, s - w / 2], outline=WALL, width=int(w))
        else:
            img = floor
            d = ImageDraw.Draw(img)

    for angle, color, tilt in FANS:
        fan(d, c + math.cos(angle) * FAN_SPREAD * k, c + math.sin(angle) * FAN_SPREAD * k, k, color, tilt,
            heading=color == PLAYER)

    return img.resize((size, size), Image.LANCZOS)


def fan(d: ImageDraw.ImageDraw, cx: float, cy: float, k: float, color, tilt: float, heading: bool) -> None:
    """Участник с мечами вокруг: клинок по радиусу, гарда поперёк (как _renderSwords), рукоять с навершием."""
    r = PLAYER_R * k
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    if heading:
        hx, hy = math.cos(-math.pi / 2 - 0.5), math.sin(-math.pi / 2 - 0.5)
        d.line([(cx, cy), (cx + hx * r * 0.9, cy + hy * r * 0.9)], fill=HEADING, width=max(1, int(2.5 * k)))

    sr = SWORD_R * k
    blade_w = max(2.5 * k, sr * 0.45)
    guard_w = max(2 * k, sr * 0.3)
    for i in range(SWORDS):
        a = tilt + i * 2 * math.pi / SWORDS
        dx, dy = math.cos(a), math.sin(a)
        nx, ny = -dy, dx
        at = (cx + dx * ICON_SWORD_ORBIT * k, cy + dy * ICON_SWORD_ORBIT * k)
        hilt = (at[0] - dx * sr * 1.1, at[1] - dy * sr * 1.1)
        tip = (at[0] + dx * sr * 1.3, at[1] + dy * sr * 1.3)
        # Рукоять от гарды к игроку и навершие.
        grip = (hilt[0] - dx * sr * 0.7, hilt[1] - dy * sr * 0.7)
        round_line(d, hilt, grip, blade_w * 0.85, HANDLE)
        pr = blade_w * 0.6
        d.ellipse([grip[0] - pr, grip[1] - pr, grip[0] + pr, grip[1] + pr], fill=GUARD)
        round_line(d, hilt, tip, blade_w, BLADE)
        round_line(d, (hilt[0] - nx * sr * 0.6, hilt[1] - ny * sr * 0.6),
                   (hilt[0] + nx * sr * 0.6, hilt[1] + ny * sr * 0.6), guard_w, GUARD)


def round_line(d: ImageDraw.ImageDraw, a, b, width: float, color) -> None:
    """Линия с круглыми концами (StrokeCap.round)."""
    d.line([a, b], fill=color, width=int(width))
    h = width / 2
    for x, y in (a, b):
        d.ellipse([x - h, y - h, x + h, y + h], fill=color)


def save(img: Image.Image, *parts: str) -> None:
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


def logo() -> Image.Image:
    icon = emblem(512, "circle")
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 132)
    small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 96)
    width, height = 1600, 560
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    img.alpha_composite(icon, (24, 24))
    d = ImageDraw.Draw(img)
    d.text((580, 110), "SPIN SWORD", font=font, fill=BLADE)
    d.text((584, 290), "ARENA", font=small, fill=ORBIT)
    return img


def main() -> None:
    save(emblem(1024, "square"), "icon.png")
    # Google Play: значок приложения 512×512 PNG (Store listing → App icon).
    save(emblem(512, "square").convert("RGB").convert("RGBA"), "play-icon-512.png")
    save(logo(), "logo.png")

    for folder, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(emblem(px, "circle"), "android", "res", f"mipmap-{folder}", "ic_launcher.png")
    for folder, px in {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}.items():
        save(emblem(px, "none"), "android", "res", f"drawable-{folder}", "ic_launcher_foreground.png")

    save(emblem(192, "circle"), "web", "icons", "Icon-192.png")
    save(emblem(512, "circle"), "web", "icons", "Icon-512.png")
    save(emblem(192, "square"), "web", "icons", "Icon-maskable-192.png")
    save(emblem(512, "square"), "web", "icons", "Icon-maskable-512.png")
    save(emblem(64, "circle"), "web", "favicon.png")


if __name__ == "__main__":
    main()
