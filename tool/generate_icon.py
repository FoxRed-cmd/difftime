#!/usr/bin/env python3
"""Генерирует иконки приложения «Разница времени».

Рисунок: два циферблата с разным положением стрелок, без текста.
  * legacy PNG 48/72/96/144/192 px — скруглённый квадрат с двумя часами;
  * adaptive foreground 108/162/216/324/432 px — прозрачный фон, рисунок
    вписан в safe zone 66 dp из 108 dp.

Запуск из корня репозитория:

    python3 tool/generate_icon.py

Скрипт детерминированный: при повторном запуске получаются те же байты.
Требуется Pillow (PIL).
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android" / "app" / "src" / "main" / "res"

# Цвета согласованы с seed-цветом темы приложения (lib/app.dart, 0xFF1F6F5C).
BACKGROUND = (31, 111, 92, 255)
FACE = (246, 241, 227, 255)
INK = (14, 58, 48, 255)

LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
FOREGROUND_SIZES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}

SUPERSAMPLE = 8

# Положение стрелок: (час, минута) для каждого циферблата.
LEFT_TIME = (10, 10)
RIGHT_TIME = (4, 40)


def _clock_angles(hour: int, minute: int) -> tuple[float, float]:
    """Углы стрелок в градусах от направления на 12 часов, по часовой стрелке."""
    minute_angle = minute * 6.0
    hour_angle = (hour % 12 + minute / 60.0) * 30.0
    return hour_angle, minute_angle


def _capsule(
    draw: ImageDraw.ImageDraw,
    start: tuple[float, float],
    end: tuple[float, float],
    width: float,
    fill,
) -> None:
    """Линия с круглыми торцами."""
    radius = width / 2.0
    draw.line([start, end], fill=fill, width=max(1, int(round(width))))
    for x, y in (start, end):
        draw.ellipse(
            [x - radius, y - radius, x + radius, y + radius],
            fill=fill,
        )


def _draw_clock(
    draw: ImageDraw.ImageDraw,
    center: tuple[float, float],
    radius: float,
    hour: int,
    minute: int,
    style: str,
) -> None:
    """Один циферблат. style: legacy | foreground."""
    cx, cy = center
    ring = radius * (0.085 if style == "legacy" else 0.10)

    draw.ellipse(
        [cx - radius, cy - radius, cx + radius, cy + radius],
        fill=FACE,
        outline=INK,
        width=max(1, int(round(ring))),
    )

    hour_angle, minute_angle = _clock_angles(hour, minute)
    hand_color = INK

    def point(angle_deg: float, length: float) -> tuple[float, float]:
        # 0° — вверх, дальше по часовой стрелке.
        rad = math.radians(angle_deg)
        return (cx + length * math.sin(rad), cy - length * math.cos(rad))

    minute_width = radius * 0.085
    hour_width = radius * 0.135
    _capsule(draw, (cx, cy), point(minute_angle, radius * 0.76), minute_width, hand_color)
    _capsule(draw, (cx, cy), point(hour_angle, radius * 0.44), hour_width, hand_color)

    hub = radius * 0.105
    draw.ellipse([cx - hub, cy - hub, cx + hub, cy + hub], fill=hand_color)


def _render_legacy(size: int) -> Image.Image:
    s = size * SUPERSAMPLE
    image = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    # Скруглённый квадрат фона.
    radius = s * 0.225
    draw.rounded_rectangle([0, 0, s - 1, s - 1], radius=radius, fill=BACKGROUND)

    # Лёгкая диагональ-подложка, чтобы фон не выглядел плоским.
    overlay = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    odraw = ImageDraw.Draw(overlay)
    odraw.polygon(
        [(0, 0), (s, 0), (0, s)],
        fill=(255, 255, 255, 10),
    )
    image = Image.alpha_composite(image, overlay)
    draw = ImageDraw.Draw(image)

    clock_radius = s * 0.212
    left = (s * 0.342, s * 0.452)
    right = (s * 0.658, s * 0.548)
    _draw_clock(draw, left, clock_radius, *LEFT_TIME, style="legacy")
    _draw_clock(draw, right, clock_radius, *RIGHT_TIME, style="legacy")

    return image.resize((size, size), Image.LANCZOS)


def _render_foreground(size: int) -> Image.Image:
    s = size * SUPERSAMPLE
    image = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    # Safe zone адаптивной иконки — круг 66 dp из 108 dp.
    safe_radius = s * (66.0 / 108.0) / 2.0
    clock_radius = s * 0.131
    offset_x = s * 0.1395
    offset_y = s * 0.005
    center_y = s * 0.5

    for center, (hour, minute) in (
        ((s * 0.5 - offset_x, center_y - offset_y), LEFT_TIME),
        ((s * 0.5 + offset_x, center_y + offset_y), RIGHT_TIME),
    ):
        _draw_clock(draw, center, clock_radius, hour, minute, style="foreground")

    # Страховка: рисунок не выходит за пределы safe zone.
    for cx, cy in (
        (s * 0.5 - offset_x, center_y - offset_y),
        (s * 0.5 + offset_x, center_y + offset_y),
    ):
        farthest = math.hypot(
            abs(cx - s * 0.5) + clock_radius,
            abs(cy - s * 0.5) + clock_radius,
        )
        if farthest > safe_radius + 0.5:
            raise SystemExit(
                f"foreground {size}px: рисунок выходит из safe zone "
                f"({farthest:.1f} > {safe_radius:.1f})"
            )

    return image.resize((size, size), Image.LANCZOS)


def main() -> int:
    for density, size in LEGACY_SIZES.items():
        target = RES / f"mipmap-{density}" / "ic_launcher.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        _render_legacy(size).save(target, "PNG", optimize=True)
        print(f"{target.relative_to(ROOT)} — {size}x{size}")

    for density, size in FOREGROUND_SIZES.items():
        target = RES / f"drawable-{density}" / "ic_launcher_foreground.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        _render_foreground(size).save(target, "PNG", optimize=True)
        print(f"{target.relative_to(ROOT)} — {size}x{size}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
