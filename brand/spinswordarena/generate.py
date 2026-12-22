#!/usr/bin/env python3
"""Иконка и лого Spin Sword Arena (TASK-60): как на экране боя; мечи — камень, ножницы, бумага (TASK-158).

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
ENEMY = (229, 57, 53)       # GamePalette.enemy (на иконке не используется)
# Соперники на иконке — не красные (TASK-158): синий и фиолетовый.
RIVAL_BLUE = (30, 136, 229)    # Material blue 600
RIVAL_PURPLE = (142, 36, 170)  # Material purple 600
HEADING = (200, 230, 201)   # GamePalette.playerHeading
BLADE = (224, 242, 241)     # надпись лого
GUARD = (255, 201, 77)      # надпись лого
ORBIT = GUARD
# Ножницы (sword_skins.dart, _scissors).
SCISSORS = (207, 216, 220)      # 0xFFCFD8DC
SCISSORS_DARK = (176, 184, 187) # то же, тень −15 %
SCISSORS_HANDLE = (229, 57, 53) # 0xFFE53935
PIVOT = (69, 90, 100)           # 0xFF455A64
PIVOT_DOT = (236, 239, 241)     # 0xFFECEFF1
# Камень и бумага (sword_skins.dart, _rock, _paper).
ROCK = (158, 158, 158)          # 0xFF9E9E9E
PAPER = (250, 250, 250)         # 0xFFFAFAFA
PAPER_LINE = (144, 164, 174)    # 0xFF90A4AE
# Размеры как в бою (engine config): игрок 18, орбита мечей 45, меч 18.
PLAYER_R = 18
SWORD_ORBIT = 45
# Точка меча на орбите (рукоять 27 + радиус меча, как в бою); длина меча 50 (SWORDS.length).
ICON_SWORD_ORBIT = 27 + 18
SWORD_LENGTH = 50
SWORD_R = 18
SWORDS = 6
# Три «вентилятора»: игрок с ножницами и соперники с камнем и бумагой по вершинам треугольника, ед от центра.
# Игрок с ножницами и соперники с камнем и бумагой: угол от центра, расстояние (ед), поворот ряда (рад), вид.
# Треугольник неравносторонний, ни одна сторона и ни один предмет не идут по горизонтали или вертикали.
FANS = [
    (math.radians(-95), 104, math.radians(20), PLAYER, "scissors"),
    (math.radians(55), 104, math.radians(47), RIVAL_BLUE, "paper"),
    (math.radians(158), 92, math.radians(40), RIVAL_PURPLE, "rock"),
]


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
    k = s * 0.34 / (80 + SWORD_ORBIT + SWORD_R * 1.3)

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

    for angle, spread, tilt, color, skin in FANS:
        fan(d, c + math.cos(angle) * spread * k, c + math.sin(angle) * spread * k, k, color, tilt,
            heading=color == PLAYER, skin=skin)

    return img.resize((size, size), Image.LANCZOS)


def shade(color, amount: float):
    """Темнее (amount < 0) или светлее, как SwordShape._shade."""
    to = 0 if amount < 0 else 255
    a = abs(amount)
    return tuple(round(v + (to - v) * a) for v in color)


def fan(d: ImageDraw.ImageDraw, cx: float, cy: float, k: float, color, tilt: float, heading: bool, skin: str) -> None:
    """Участник с мечами вокруг — ножницы, камень или бумага, как SwordShape в бою."""
    r = PLAYER_R * k
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    if heading:
        hx, hy = math.cos(-math.pi / 2 - 0.5), math.sin(-math.pi / 2 - 0.5)
        d.line([(cx, cy), (cx + hx * r * 0.9, cy + hy * r * 0.9)], fill=HEADING, width=max(1, int(2.5 * k)))

    sr = SWORD_R * k
    width = max(2.5 * k, sr * 0.45)
    extra = max(0.0, SWORD_LENGTH - SWORD_R * 2) * k
    start = -sr * 1.1
    tip = sr * 1.3 + extra + width / 2
    length = tip - start
    ring = sr * 0.26

    for i in range(SWORDS):
        a = tilt + i * 2 * math.pi / SWORDS
        dx, dy = math.cos(a), math.sin(a)
        ox, oy = cx + dx * ICON_SWORD_ORBIT * k, cy + dy * ICON_SWORD_ORBIT * k

        def p(x: float, y: float):
            """Точка рисунка: x — от владельца наружу, y — поперёк."""
            return (ox + dx * x - dy * y, oy + dy * x + dx * y)

        if skin == "rock":
            rock(d, p, start, tip, length, sr)
            continue
        if skin == "paper":
            paper(d, p, start, tip, length, sr)
            continue

        pivot_x = start + length * 0.4
        for side in (-1.0, 1.0):
            ring_x, ring_y = start + length * 0.1, side * sr * 0.32
            round_line(d, p(ring_x + ring * 0.8, ring_y - side * ring * 0.2), p(pivot_x, 0), sr * 0.16, SCISSORS_HANDLE)
            rc = p(ring_x, ring_y)
            outer = ring + sr * 0.07
            d.ellipse([rc[0] - outer, rc[1] - outer, rc[0] + outer, rc[1] + outer], outline=SCISSORS_HANDLE,
                      width=max(1, int(sr * 0.14)))
            d.polygon([p(pivot_x - sr * 0.1, side * sr * 0.06), p(pivot_x + sr * 0.1, -side * sr * 0.16),
                       p(tip, -side * sr * 0.2), p(start + length * 0.6, side * sr * 0.02)],
                      fill=SCISSORS if side < 0 else SCISSORS_DARK)
        pc = p(pivot_x, 0)
        for rr, col in ((sr * 0.1, PIVOT), (sr * 0.04, PIVOT_DOT)):
            d.ellipse([pc[0] - rr, pc[1] - rr, pc[0] + rr, pc[1] + rr], fill=col)


def outline(d: ImageDraw.ImageDraw, points, width: float, color) -> None:
    """Замкнутый контур с круглыми углами."""
    for a, b in zip(points, points[1:] + points[:1]):
        round_line(d, a, b, width, color)


def rock(d: ImageDraw.ImageDraw, p, start: float, tip: float, length: float, sr: float) -> None:
    """Камень (SwordShape._rock): глыба в половину длины меча, посередине."""
    h = length / 2 * 0.42
    lo, hi = start + length / 4, tip - length / 4

    def x(share: float) -> float:
        return lo + (hi - lo) * share

    body = [p(lo, h * 0.1), p(x(0.06), -h * 0.7), p(x(0.3), -h * 0.95), p(x(0.58), -h * 0.8), p(x(0.82), -h * 0.62),
            p(hi, -h * 0.05), p(x(0.88), h * 0.6), p(x(0.6), h * 0.9), p(x(0.28), h * 0.82), p(x(0.05), h * 0.62)]
    d.polygon(body, fill=shade(ROCK, -0.25))
    d.polygon([p(x(0.06), -h * 0.7), p(x(0.3), -h * 0.95), p(x(0.58), -h * 0.8), p(x(0.82), -h * 0.62),
               p(x(0.7), h * 0.05), p(x(0.35), h * 0.15), p(x(0.1), 0)], fill=ROCK)
    d.polygon([p(x(0.3), -h * 0.95), p(x(0.58), -h * 0.8), p(x(0.42), -h * 0.45)], fill=shade(ROCK, 0.35))
    outline(d, body, sr * 0.07, shade(ROCK, -0.5))


def paper(d: ImageDraw.ImageDraw, p, start: float, tip: float, length: float, sr: float) -> None:
    """Бумага (SwordShape._paper): лист с загнутым уголком у острия и строчками."""
    h = length / 2 * 0.36
    fold = h * 0.6
    lo, hi = start + length / 4, tip - length / 4
    d.polygon([p(lo, -h), p(hi - fold, -h), p(hi, -h + fold), p(hi, h), p(lo, h)], fill=PAPER)
    d.polygon([p(hi - fold, -h), p(hi - fold, -h + fold), p(hi, -h + fold)], fill=shade(PAPER, -0.2))
    for y in (-0.45, 0.0, 0.45):
        round_line(d, p(lo + (hi - lo) * 0.08, y * h), p(hi - fold * (1.3 if y < 0 else 0.5), y * h), sr * 0.07, PAPER_LINE)
    outline(d, [p(lo, -h), p(hi, -h), p(hi, h), p(lo, h)], sr * 0.05, shade(PAPER, -0.35))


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
