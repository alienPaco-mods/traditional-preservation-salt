"""The soap icons (mock WIP/TPCore/art/soap_mock.png; user, session 104): Mold of Soap, vanilla's Wooden Brick Mold
seen from above with the curd setting in it between its partitions, and Soap (Curing) B, a rough-cut tan bar. A
one-pixel outline in a dark of each one's colour.

Usage: python3 tools/soap_icons.py  (also run by build_tileset.py)
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw

ICON, SS = 32, 8
CURD = (238, 230, 200)
BOX = [(110, 74, 44), (140, 98, 60), (168, 124, 80)]
BAR_TAN = [(170, 140, 92), (198, 168, 116), (220, 196, 150)]


def poly(draw, pts, colour):
    draw.polygon([(x * SS, y * SS) for x, y in pts], fill=colour + (255,))


def hard_edges(tile, cut=128):
    alpha = tile.getchannel("A").point(lambda a: 255 if a >= cut else 0)
    tile = tile.copy()
    tile.putalpha(alpha)
    return tile


def outlined(image, colour):
    out = image.copy()
    src, px = image.load(), out.load()
    for y in range(image.height):
        for x in range(image.width):
            if src[x, y][3] >= 128:
                continue
            near = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            if any(0 <= nx < image.width and 0 <= ny < image.height and src[nx, ny][3] >= 128 for nx, ny in near):
                px[x, y] = colour + (255,)
    return out


def finish(layer, edge):
    return outlined(hard_edges(layer.resize((ICON, ICON), Image.LANCZOS)), edge)


def specks(layer, colours, count, box, size, seed):
    grain = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(grain)
    rng = random.Random(seed)
    x0, y0, x1, y1 = box
    for _ in range(count):
        x, y = rng.uniform(x0, x1), rng.uniform(y0, y1)
        r = rng.uniform(size * 0.6, size * 1.3)
        draw.ellipse(((x - r) * SS, (y - r * 0.8) * SS, (x + r) * SS, (y + r * 0.8) * SS), fill=rng.choice(colours) + (255,))
    clipped = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    clipped.paste(grain, (0, 0), layer.split()[3])
    layer.alpha_composite(clipped)


def mould_icon():
    layer = Image.new("RGBA", (ICON * SS, ICON * SS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    poly(draw, [(3, 15), (17, 8), (29, 14), (15, 21)], BOX[2])
    poly(draw, [(3, 15), (15, 21), (15, 26), (3, 20)], BOX[1])
    poly(draw, [(15, 21), (29, 14), (29, 19), (15, 26)], BOX[0])
    poly(draw, [(6, 15), (17, 9.6), (26, 14), (15, 19.4)], CURD)
    for k in (1, 2):   # the mold's two partitions
        a = (6 + (17 - 6) * k / 3, 15 - (15 - 9.6) * k / 3)
        b = (15 + (26 - 15) * k / 3, 19.4 - (19.4 - 14) * k / 3)
        draw.line((a[0] * SS, a[1] * SS, b[0] * SS, b[1] * SS), fill=BOX[1] + (255,), width=SS)
    return finish(layer, (70, 46, 26))


def curing_icon():
    layer = Image.new("RGBA", (ICON * SS, ICON * SS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    top, left, right = BAR_TAN[2], BAR_TAN[1], BAR_TAN[0]
    poly(draw, [(6, 15), (17, 10), (27, 15), (16, 20)], top)
    poly(draw, [(6, 15), (16, 20), (16, 25), (6, 20)], left)
    poly(draw, [(16, 20), (27, 15), (27, 20), (16, 25)], right)
    specks(layer, [left, right, top], 26, (6, 10, 27, 25), 0.7, 11)
    return finish(layer, (96, 84, 60))


def write_icons(textures):
    mould_icon().save(textures / "Item_SoapMould.png")
    curing_icon().save(textures / "Item_SoapCuring.png")


if __name__ == "__main__":
    write_icons(Path(__file__).resolve().parent.parent / "42" / "media" / "textures")
