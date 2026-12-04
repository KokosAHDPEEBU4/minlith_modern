"""Генерация иконки приложения MINLITH (assets/minlith.ico).

Рисует кристалл-минерал на тёмной плитке (в тон тёмной теме) и сохраняет
в .ico с набором размеров 256/64/48/32/16. Запуск: python scripts/make_icon.py
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 256
BG = (30, 36, 48, 255)          # тёмная плитка
BASE = (91, 127, 255, 255)      # основной синий кристалла
LEFT = (130, 163, 255, 255)     # светлая грань
RIGHT = (63, 86, 200, 255)      # тёмная грань
EDGE = (15, 20, 32, 255)        # обводка
OUT = Path(__file__).resolve().parent.parent / "assets" / "minlith.ico"


def build() -> Image.Image:
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # скруглённая плитка
    d.rounded_rectangle([8, 8, SIZE - 8, SIZE - 8], radius=56, fill=BG)

    # силуэт кристалла: корона (трапеция) + павильон (треугольник)
    top_l, top_r = (88, 66), (168, 66)
    gird_l, gird_r = (52, 118), (204, 118)
    culet = (128, 200)
    mid_top, mid_gird = (128, 66), (128, 118)

    d.polygon([top_l, top_r, gird_r, gird_l], fill=BASE)
    d.polygon([gird_l, gird_r, culet], fill=BASE)
    # грани: светлая левая, тёмная правая
    d.polygon([top_l, mid_top, mid_gird, gird_l], fill=LEFT)
    d.polygon([mid_top, top_r, gird_r, mid_gird], fill=RIGHT)
    d.polygon([gird_l, mid_gird, culet], fill=LEFT)
    d.polygon([mid_gird, gird_r, culet], fill=RIGHT)
    # рёбра
    d.line([mid_top, mid_gird], fill=EDGE, width=3)
    d.line([top_l, top_r], fill=EDGE, width=3)
    d.line([gird_l, gird_r], fill=EDGE, width=3)
    # контур силуэта
    d.line([top_l, gird_l], fill=EDGE, width=4)
    d.line([top_r, gird_r], fill=EDGE, width=4)
    d.line([gird_l, culet], fill=EDGE, width=4)
    d.line([gird_r, culet], fill=EDGE, width=4)
    # блик на левой грани
    d.line([top_l[0] + 14, top_l[1] + 10, gird_l[0] + 10, gird_l[1] - 6],
           fill=(255, 255, 255, 90), width=6)
    return img


def main() -> None:
    img = build()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(
        OUT,
        format="ICO",
        sizes=[(256, 256), (64, 64), (48, 48), (32, 32), (16, 16)],
    )
    print(f"OK: {OUT}")


if __name__ == "__main__":
    main()
