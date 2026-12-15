#!/usr/bin/env python3
"""Иконка и лого Spin Sword Arena (TASK-60).

Запуск из services/front: python3 brand/spinswordarena/generate.py
Пишет:
  brand/spinswordarena/android/res/...  — mipmap и адаптивная иконка (оверлей ресурсов Android)
  brand/spinswordarena/web/...          — иконки и favicon веба (оверлей web/)
  brand/spinswordarena/icon.png         — иконка 1024 (стор, сайт)
  brand/spinswordarena/logo.png         — лого: иконка + надпись (сайт, стор)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.abspath(__file__))
SS = 4  # суперсэмплинг

BG = (14, 20, 36)
BG_EDGE = (6, 9, 18)
ORBIT = (255, 201, 77)
BLADE = (226, 232, 240)
BLADE_SHADE = (148, 163, 184)
GUARD = (255, 193, 7)
HANDLE = (92, 64, 51)
CORE = (64, 196, 255)
CORE_RIM = (225, 245, 255)
TRAIL = (255, 201, 77)
SWORDS = 4
TILT = -math.pi / 4


def radial_background(size: int, circle: bool) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = img.load()
    c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - c, y - c) / c
            if circle and d > 1:
                continue
            t = min(1.0, d)
            px[x, y] = tuple(int(BG[i] * (1 - t) + BG_EDGE[i] * t) for i in range(3)) + (255,)
    return img


def sword(draw: ImageDraw.ImageDraw, cx: float, cy: float, angle: float, length: float, width: float) -> None:
    """Меч по касательной к орбите: остриё по направлению вращения (против часовой)."""
    dx, dy = math.cos(angle), math.sin(angle)
    nx, ny = -dy, dx
    hilt = length * 0.28
    tip = (cx + dx * length * 0.62, cy + dy * length * 0.62)
    base = (cx - dx * length * 0.08, cy - dy * length * 0.08)
    w = width / 2
    blade = [
        (base[0] + nx * w, base[1] + ny * w),
        (tip[0] - dx * width * 1.2 + nx * w, tip[1] - dy * width * 1.2 + ny * w),
        tip,
        (tip[0] - dx * width * 1.2 - nx * w, tip[1] - dy * width * 1.2 - ny * w),
        (base[0] - nx * w, base[1] - ny * w),
    ]
    draw.polygon(blade, fill=BLADE)
    # Тень на одной половине клинка — объём.
    draw.polygon([blade[0], blade[1], tip, (base[0], base[1])], fill=BLADE_SHADE)
    # Гарда.
    g = width * 1.9
    gc = base
    gt = width * 0.45
    draw.polygon([
        (gc[0] + nx * g + dx * gt, gc[1] + ny * g + dy * gt),
        (gc[0] + nx * g - dx * gt, gc[1] + ny * g - dy * gt),
        (gc[0] - nx * g - dx * gt, gc[1] - ny * g - dy * gt),
        (gc[0] - nx * g + dx * gt, gc[1] - ny * g + dy * gt),
    ], fill=GUARD)
    # Рукоять и навершие.
    h0 = (gc[0] - dx * gt, gc[1] - dy * gt)
    h1 = (gc[0] - dx * hilt, gc[1] - dy * hilt)
    hw = width * 0.32
    draw.polygon([
        (h0[0] + nx * hw, h0[1] + ny * hw), (h1[0] + nx * hw, h1[1] + ny * hw),
        (h1[0] - nx * hw, h1[1] - ny * hw), (h0[0] - nx * hw, h0[1] - ny * hw),
    ], fill=HANDLE)
    r = width * 0.55
    draw.ellipse([h1[0] - r, h1[1] - r, h1[0] + r, h1[1] + r], fill=GUARD)


def emblem(size: int, background: str) -> Image.Image:
    """background: "circle" — круг; "square" — квадрат; "none" — прозрачный (передний план адаптивной)."""
    s = size * SS
    img = radial_background(s, background == "circle") if background != "none" else Image.new("RGBA", (s, s), (0, 0, 0, 0))
    if background == "square":
        img = Image.new("RGBA", (s, s), BG + (255,))
        img.alpha_composite(radial_background(s, False))
    c = s / 2
    orbit = s * 0.30
    sword_len = s * 0.30
    sword_w = s * 0.045

    # След вращения: дуги за каждым мечом.
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for i in range(SWORDS):
        a = TILT + i * 2 * math.pi / SWORDS
        start = math.degrees(a) - 70
        gd.arc([c - orbit, c - orbit, c + orbit, c + orbit], start, math.degrees(a) - 8, fill=TRAIL + (150,), width=int(s * 0.03))
    glow = glow.filter(ImageFilter.GaussianBlur(s * 0.008))
    img.alpha_composite(glow)

    d = ImageDraw.Draw(img)
    # Игрок в центре.
    core = s * 0.10
    d.ellipse([c - core * 1.18, c - core * 1.18, c + core * 1.18, c + core * 1.18], fill=CORE_RIM)
    d.ellipse([c - core, c - core, c + core, c + core], fill=CORE)

    for i in range(SWORDS):
        a = TILT + i * 2 * math.pi / SWORDS
        px, py = c + math.cos(a) * orbit, c + math.sin(a) * orbit
        sword(d, px, py, a + math.pi / 2, sword_len, sword_w)

    return img.resize((size, size), Image.LANCZOS)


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
