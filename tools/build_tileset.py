#!/usr/bin/env python3
"""Builds the Traditional Preservation (Salt) tileset (42/media/traditionalpreservationsalt.tiles and texturepacks/traditionalpreservationsalt.pack).

Tile 0 is the empty Leaching Vat, its catch tub empty. VAT_LOOK_FIRST on are its looks, the bed's soil and the tub's
level, a tile a facing each. They are overlays, so each repaints the whole vat to keep the frame in front. Tiles 2, 3,
10 and 11 are the old leaching and finished overlays, kept for the vat's unused SpriteOverlayConfig. PATCH_TILES are the mineral soil that marks a salt lick, one
for each combination of sides with a neighbour, and WORKED_TILES the same once worked out. SPRING_TILES and
SPRING_DRY_TILES are a lick's brine springs the same way, running and drawn dry. Tile 9 is the vat a quarter turn
round. The narrow end is the front, so tile 0 faces east and tile 9 south.
Workstations need their own sprite: the game refuses to load a world if two entities share one.

It also writes the item icons and bucket model textures to 42/media/textures. The buckets are vanilla art with the
fluid recoloured, so they read the game's files. The Evaporated Salt icon and pile texture are painted here. The Bag of Salt is vanilla's
Sugar bag retinted and relabelled.

Usage: python3 tools/build_tileset.py [path/to/ProjectZomboid/projectzomboid]
Needs Pillow. Rerun after editing the colours or sizes below.
"""
import math
import os
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(os.environ.get("TPCORE", Path(__file__).resolve().parents[2] / "TraditionalPreservationCore")) / "tools"))
import pzart  # noqa: E402
from pzart import TILE_W, TILE_H, shrink, tint  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parent))
import salt_pan_tiles as pan_art  # noqa: E402

NAME = "traditionalpreservationsalt"
TILESET = NAME + "_01"
COLUMNS, ROWS = 8, 22
PAGE_SIZE = 2048  # the vat's looks (tiles 96 on) no longer fit on 1024
SUPERSAMPLE = 4

# The vat, after the plank leaching vats at Mammoth Cave: a V-shaped trough in a log frame.
# x and y are in tiles from the middle of the floor (+x runs down-right, +y down-left), z in pixels.
TROUGH_X = (-0.33, 0.27)
TROUGH_FLARE = 0.07  # how far the rim overhangs the keel at each end
RIM_HALF_WIDTH, KEEL_HALF_WIDTH = 0.31, 0.05
RIM_Z, KEEL_Z = 66, 12
SIDE_BOARDS, END_BOARDS = 6, 4
RIM_THICKNESS = 0.05  # tiles: how thick the boards look from above
RIM_LIP = 4.0  # pixels: the rim's outer face
RIM_TOP = (150, 108, 72)
BATTEN_RADIUS = 1.7
POST_X, POST_Y = 0.43, 0.41
POST_HEIGHT, RAIL_Z = 92, 80
POST_RADIUS, RAIL_RADIUS, SILL_RADIUS = 3.0, 2.6, 3.4
SIDE_WOOD = (112, 74, 46)
END_WOOD = (66, 45, 30)
# A quarter turn round, the long side is away from the light and the end faces it.
TURNED_SIDE_WOOD = (72, 49, 33)
TURNED_END_WOOD = (116, 77, 48)
INSIDE_WOOD = (100, 68, 44)
LOG = (94, 64, 42)
CHARRED_LOG = (44, 36, 31)
CUT_END = (186, 146, 116)
BOARD_SEAM = (30, 20, 14)
BOARD_GRAIN = (0.74, 0.86, 0.94, 1.06, 1.16)
BEAM_DARK_FACE = 0.56
VAT_WEATHER = 0.3
DUST = (150, 138, 122)
VAT_SEED = 1810
SOIL_DROP = 9  # pixels below the rim
DRY_SOIL = (150, 132, 108)
WET_SOIL = (62, 50, 42)
SPENT_SOIL = (128, 112, 94)
# The catch tub under the keel's spout: an oval coopered tub (no metal in the build), its long side parallel to the
# vat's front, sides tapering to a smaller base, two withy hoops and a taller stave with a hand-hole at each end.
TUB_POSITION = (0.38, -0.02)
TUB_A, TUB_B = 0.13, 0.22  # tiles: half its size along the trough, and along the vat's front (the long side)
TUB_BASE = 0.84  # the base is this much smaller than the rim
TUB_DEPTH = 13.0  # pixels
TUB_STAVES = 22
TUB_HOOP = (92, 74, 48)  # bent withy, paler than the staves
TUB_LUG_HEIGHT = 6.0  # pixels the end staves stand above the rim
TUB_LEVELS = {"empty": 0.0, "low": 0.35, "full": 0.9}
BRINE = (138, 126, 90)
DRIP = (150, 170, 176)
SOILS = {"dry": DRY_SOIL, "wet": WET_SOIL, "spent": SPENT_SOIL,
         # Wood ash for soap (mock WIP/TPCore/art/vat_ash_mock.png, user's go session 104): pale grey dry, dark wet,
         # grey-white washed out; its tub holds Potash Liquor.
         "ashdry": (172, 170, 164), "ashwet": (78, 76, 72), "ashspent": (204, 200, 190)}
POTASH = (150, 104, 52)
SHADOW = (0, 0, 0, 90)

# The empty shaker is vanilla's. The cap's lower edge runs from this point on the icon at this slope.
SHAKER_CAP_EDGE = (7, 14)
SHAKER_CAP_SLOPE = 0.46
SHAKER_OUTLINE = 70
SHAKER_HIGHLIGHT = 225
SHAKER_GLASS = (206, 226, 232, 90)
# On SaltPepper.png: bare glass to copy, and the salt it covers.
SHAKER_GLASS_SAMPLE = (7, 14, 22, 22)
SHAKER_SALT_AREA = (5, 24, 26, 61)
CRUST = (214, 208, 190)
CRUST_BRIGHT = (236, 233, 222)
# Dark mineral soil scattered with salt grains. Worked out, it is paler and most of the grains are gone.
MINERAL_SOIL = (20, 16, 15)
MINERAL_SOIL_LIGHT = (40, 32, 28)
WORKED_SOIL = (60, 49, 40)
WORKED_SOIL_LIGHT = (82, 68, 55)
SALT_GRAIN = (236, 234, 226)
WORKED_GRAIN = (176, 170, 158)
SALT_GRAINS, WORKED_GRAINS = 120, 20
PATCH_SEED = 42
# Measured from vanilla's floor tiles, which step 64 by 32 on the grid. The soil must fit this exactly, or grass shows
# between tiles. pzart's FOOT and DIAMOND_HALF are a little smaller, which suits the vat standing inside its tile.
FLOOR_MIDDLE = (62.5, 223.5)
FLOOR_HALF_W, FLOOR_HALF_H = 64, 32
# In tiles. An open side sits PATCH_INSET in from the tile edge and wanders by PATCH_RAGGED either way.
PATCH_INSET, PATCH_RAGGED = 0.1, 0.16
PATCH_SEAM = 0.025  # joined sides overlap by a pixel or two, so no line of grass shows between tiles
PATCH_ROUNDING = 22
SIDE_N, SIDE_E, SIDE_S, SIDE_W = 1, 2, 4, 8  # must match TraditionalPreservationSalt.edgeMask
# The vat facing east, then south: empty, then the old leaching and finished overlays. The Lua reads these from the
# generated Tiles.lua.
VAT_TILES = {"E": (0, 2, 3), "S": (9, 10, 11)}
VAT_FACES = ("E", "S")
# The vat's looks (TraditionalPreservationSaltVat's S.vatLook): "soil:tub", a tile a facing (E, then S) from
# VAT_LOOK_FIRST. An empty bed with an empty tub is the bare vat.
VAT_LOOK_FIRST = 96
VAT_LOOK_NAMES = ([f"{soil}:{tub}" for soil in ("dry", "wet", "spent") for tub in TUB_LEVELS] + ["none:low", "none:full"]
                  + [f"{soil}:{tub}" for soil in ("ashdry", "ashwet", "ashspent") for tub in TUB_LEVELS]
                  + ["ashnone:low", "ashnone:full"])
VAT_LOOKS = {name: VAT_LOOK_FIRST + 2 * i for i, name in enumerate(VAT_LOOK_NAMES)}
# Soap curing on TP Core's Drying Frame (tools/soap_rack_art.py): a tile for each frame spot, by its look (curing,
# cured: soap_rack_art.LOOKS) and facing, from SOAP_SPOTS (soap_spot).
SOAP_SPOTS = 140
SOAP_FACES = 2
# Indexed by side mask.
PATCH_TILES = (1, 4, 5, *range(12, 25))
WORKED_TILES = (6, 7, 8, *range(25, 38))
# Spring tiles, by side mask too: running with brine, then drawn dry.
SPRING_TILES = tuple(range(38, 54))
SPRING_DRY_TILES = tuple(range(54, 70))
# The Stone Hearth with the salt pan fitted (tools/salt_pan_tiles.py): one tile a facing (S, E) for each look, what shows
# in the pan and the fire, from PAN_FIRST; then the brine's overlay, still and boiling.
PAN_FACES = ("S", "E")
PAN_FIRST = 72
PAN_LOOKS = {contents + fire: PAN_FIRST + 2 * i for i, (contents, fire) in
             enumerate((c, f) for c in pan_art.CONTENTS for f in pan_art.FIRES)}
PAN_SURFACES = {kind: PAN_FIRST + 2 * (len(PAN_LOOKS) + i) for i, kind in enumerate(pan_art.SURFACES)}
# A brine spring is a shallow pool with a white rim of salt where the brine dries, inside a thin band of the lick's
# mineral soil. Its outline is drawn as the soil's but by
# its own kind's neighbours, so joined springs make one pool. Drawn dry, the pool is damp mud with a wider crust.
POOL = (48, 64, 80)
POOL_LIGHT = (60, 80, 96)
DRY_MUD = (52, 42, 34)
DRY_MUD_LIGHT = (74, 62, 50)
RIME = (198, 194, 180)
RIME_SHOW = (0.5, 0.9)  # how much of the rim is salt, by noise; the rest shows the pool or mud through
RIM_WIDTH, DRY_RIM_WIDTH = 0.08, 0.12  # in tiles, in from the outline
SOIL_BORDER = 0.06  # a thin band of the lick's mineral soil outside the rim
POOL_GLINTS, DRY_GRAINS = 14, 40

ICON_SIZE = 32
SALT = (226, 224, 218)
SALT_SHADOW = (176, 174, 170)
SALT_OUTLINE = (24, 20, 22)
SALT_PILE_SEED = 7
SALT_TEXTURE_SIZE = 64  # the same as vanilla's Poultice texture, which is plain grain all over
# Name stem: (colour, whether it is solid). Solids get a rough, matt finish instead of the fluid's shading.
BUCKET_CONTENTS = {"BucketBrine": (BRINE, False), "BucketSaltCrust": (CRUST_BRIGHT, True)}
SOLID_SPECKS = (0.72, 1.08)
# The Sugar bag's blue band and pink ring become kraft paper and brown print.
BAG_BAND = (196, 168, 124)
BAG_PRINT = (112, 82, 58)
BAG_PAPER = (240, 238, 232)
BAG_LABEL = (5, 39, 26, 76)  # the oval around SUGAR on the model texture
BAG_SMALL_LABEL = (32, 52, 45, 63)
LETTERS = {"S": ("111", "100", "111", "001", "111"), "A": ("111", "101", "111", "101", "101"),
           "L": ("100", "100", "100", "100", "111"), "T": ("111", "010", "010", "010", "010")}

TILE_PROPS = {
    # The engine only links the facings of tiles with a GroupName, and that link lets a moved vat rotate.
    **{index: [("BlocksPlacement", ""), ("CustomName", "Vat"), ("Facing", facing), ("GroupName", "Leaching"), ("IsMoveAble", ""), ("PickUpWeight", "200"), ("solidtrans", "")]
       for facing, (index, _, _) in VAT_TILES.items()},
    **{index: [("CustomName", "Salt Lick")] for index in PATCH_TILES + WORKED_TILES},
    **{index: [("CustomName", "Brine Spring")] for index in SPRING_TILES + SPRING_DRY_TILES},
    # Fireplaces, as TP Core's Stone Hearth (Cauldron) tiles, the slab a crafting surface as theirs: the fire box stays open under the pan, as on the bare
    # Stone Hearth (capacity 15, TP Core's StoneHearth.FIREBOX_CAPACITY: one full bucket of brine, 11). No GroupName:
    # only the bare Stone Hearth's plain tile carries it.
    **{base + offset: sorted([("BlocksPlacement", ""), ("ContainerCapacity", "15"), ("ContainerPosition", "Low"),
                              ("CustomName", "HearthSaltPan"), ("Facing", facing), ("GenericCraftingSurface", "true"),
                              ("IsMoveAble", ""),
                              ("IsoType", "IsoFireplace"), ("PickUpWeight", "100"), ("container", "woodstove"),
                              ("solidtrans", "")])
       for base in PAN_LOOKS.values() for offset, facing in enumerate(PAN_FACES)},
}


def new_layer():
    return pzart.new_layer(SUPERSAMPLE)


turned = False  # swaps x and y, which turns the vat a quarter while keeping the back-to-front order


def project(x, y, z=0.0):
    """pzart.project on the supersampled layer, turned a quarter when turned is set."""
    if turned:
        x, y = y, x
    x, y = pzart.project(x, y, z)
    return x * SUPERSAMPLE, y * SUPERSAMPLE


def lerp(a, b, amount):
    return tuple(a[i] + (b[i] - a[i]) * amount for i in range(len(a)))


def paint_boards(draw, rng, first, second, boards, colour, light, ragged=0.0):
    """Fills the face between two edges with boards that run from the first edge to the second. They follow
    vanilla's rain barrels: even tone, fine grain and a thin dark seam."""
    s = SUPERSAMPLE
    for i in range(boards):
        t0, t1 = i / boards, (i + 1) / boards
        lift = (0, 0, rng.uniform(0, ragged))
        start = [tuple(map(sum, zip(lerp(*first, t), lift))) for t in (t0, t1)]
        end = [lerp(*second, t) for t in (t1, t0)]
        shade = light * rng.uniform(0.93, 1.07)
        draw.polygon([project(*point) for point in start + end], fill=tint(colour, shade))
        for _ in range(26):
            t = rng.uniform(t0, t1)
            along, run = rng.random(), rng.uniform(0.08, 0.3)
            grain = [project(*lerp(lerp(first[0], first[1], t), lerp(second[0], second[1], t), u)) for u in (along, min(1, along + run))]
            draw.line(grain, fill=tint(colour, shade * rng.choice(BOARD_GRAIN)), width=max(1, s // 2))
        seam = [project(*lerp(*edge, t1)) for edge in (first, second)]
        draw.line(seam, fill=BOARD_SEAM + (255,), width=max(2, s * 3 // 4))


def paint_log(draw, rng, start, end, radius, colour, cap=True):
    """A sawn beam after vanilla's butcher hook: one lit face, one dark, grain along it, and pale end grain."""
    s = SUPERSAMPLE
    a, b = project(*start), project(*end)
    length = math.hypot(b[0] - a[0], b[1] - a[1])
    ux, uy = (b[0] - a[0]) / length, (b[1] - a[1]) / length
    nx, ny = -uy, ux
    if (abs(uy) > abs(ux) and nx < 0) or (abs(uy) <= abs(ux) and ny < 0):
        nx, ny = -nx, -ny  # points to the dark side
    w = radius * s

    def strip(near, far):
        return [(a[0] + nx * near, a[1] + ny * near), (b[0] + nx * near, b[1] + ny * near),
                (b[0] + nx * far, b[1] + ny * far), (a[0] + nx * far, a[1] + ny * far)]

    for near, far, shade in ((-w, 0, 1.0), (0, w, BEAM_DARK_FACE)):
        draw.polygon(strip(near, far), fill=tint(colour, shade))
        for _ in range(int(length / s * radius * 0.7)):
            t = rng.random()
            run = min(rng.uniform(3, 12) * s / length, 1 - t)
            across = rng.uniform(near, far)
            first = (a[0] + (b[0] - a[0]) * t + nx * across, a[1] + (b[1] - a[1]) * t + ny * across)
            second = (first[0] + (b[0] - a[0]) * run, first[1] + (b[1] - a[1]) * run)
            draw.line([first, second], fill=tint(colour, shade * rng.choice(BOARD_GRAIN)), width=max(1, s // 2))
    draw.line(strip(0, 0)[:2], fill=BOARD_SEAM + (255,), width=max(1, s // 2))
    draw.line(strip(w, w)[:2], fill=BOARD_SEAM + (255,), width=max(1, s // 2))
    if cap:
        lift = (ux * w * 0.8, uy * w * 0.8)
        corners = strip(-w, w)[1:3]
        draw.polygon(corners + [(corners[1][0] + lift[0], corners[1][1] + lift[1]), (corners[0][0] + lift[0], corners[0][1] + lift[1])], fill=tint(CUT_END, 1.0))


def weather(tile, seed, depth):
    """Mottles a finished tile with dirt, grain and water stains running down it, because vanilla art is
    hand painted and never flat."""
    return pzart.weather(tile, random.Random(seed), depth, streaks=True)


def paint_soil(draw, soil):
    """The soil heaped in the trough, a little below the rim."""
    rng = random.Random(VAT_SEED + 1)
    z = RIM_Z - SOIL_DROP
    depth = SOIL_DROP / (RIM_Z - KEEL_Z)
    back = lerp((TROUGH_X[0] - TROUGH_FLARE,), (TROUGH_X[0],), depth)[0]
    front = lerp((TROUGH_X[1] + TROUGH_FLARE,), (TROUGH_X[1],), depth)[0]
    half = lerp((RIM_HALF_WIDTH,), (KEEL_HALF_WIDTH,), depth)[0]
    draw.polygon([project(back, -half, z), project(front, -half, z), project(front, half, z), project(back, half, z)], fill=tint(soil, 0.9))
    for _ in range(170):
        x, y = project(rng.uniform(back, front), rng.uniform(-half, half), z + rng.uniform(0, 2))
        r = rng.uniform(0.6, 2.0) * SUPERSAMPLE
        draw.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=tint(soil, rng.uniform(0.72, 1.2)))


def paint_tub(draw, level, dripping, liquid=None):
    """The catch tub under the keel's spout, lit from the left like everything else; level 0 to 1."""
    s = SUPERSAMPLE
    rng = random.Random(VAT_SEED + 7)
    px, py = TUB_POSITION
    h = TUB_DEPTH

    def at(angle, z, scale=1.0):
        t = TUB_BASE + (1 - TUB_BASE) * (min(z, h) / h)
        return project(px + math.cos(angle) * TUB_A * t * scale, py + math.sin(angle) * TUB_B * t * scale, z)

    def faces_viewer(angle):
        return math.cos(angle) / TUB_A + math.sin(angle) / TUB_B > 0

    def lug(end):
        width = 0.45
        quad = [at(end - width, h), at(end + width, h), at(end + width * 0.8, h + TUB_LUG_HEIGHT), at(end - width * 0.8, h + TUB_LUG_HEIGHT)]
        draw.polygon(quad, fill=tint(SIDE_WOOD, 0.9))
        x, y = at(end, h + TUB_LUG_HEIGHT * 0.45)
        draw.ellipse([x - s * 1.4, y - s * 0.7, x + s * 1.4, y + s * 0.7], fill=tint(INSIDE_WOOD, 0.4))

    steps = TUB_STAVES * 3
    angles = [2 * math.pi * i / steps for i in range(steps)]
    lug(-math.pi / 2)  # the far end of the long axis, behind everything
    # Inside: the far staves through the open top, then the floor boards, then what it holds.
    draw.polygon([at(a, h) for a in angles], fill=tint(INSIDE_WOOD, 0.62))
    floor_z = 0.8
    draw.polygon([at(a, floor_z, 0.96) for a in angles], fill=tint(INSIDE_WOOD, 0.85))
    if level > 0:
        z = floor_z + (h - 1.4 - floor_z) * level
        draw.polygon([at(a, z, 0.98) for a in angles], fill=tint(liquid or BRINE, 1.0))
    # The near staves with their seams and grain.
    for i in range(steps):
        a0, a1 = angles[i], angles[(i + 1) % steps]
        mid = (a0 + a1) / 2
        nx, ny = math.cos(mid) / TUB_A, math.sin(mid) / TUB_B
        if nx + ny <= 0:
            continue
        light = 0.72 + 0.34 * (ny - nx) / (abs(nx) + abs(ny))
        shade = light * (0.94 + 0.12 * random.Random(i // 3).random())
        draw.polygon([at(a0, 0), at(a1, 0), at(a1, h), at(a0, h)], fill=tint(SIDE_WOOD, shade))
        if i % 3 == 0:
            draw.line([at(a0, 0), at(a0, h)], fill=BOARD_SEAM + (255,), width=max(1, s // 2))
        for _ in range(2):
            a = a0 + (a1 - a0) * rng.random()
            v0 = rng.uniform(0.05, 0.6)
            draw.line([at(a, h * v0), at(a, h * min(1, v0 + rng.uniform(0.2, 0.4)))],
                      fill=tint(SIDE_WOOD, shade * rng.choice(BOARD_GRAIN)), width=max(1, s // 2))
    near = sorted([a for a in angles + [angles[0]] if faces_viewer(a)], key=lambda a: (a - math.pi * 1.25) % (2 * math.pi))
    for hoop in (0.22, 0.72):
        band = [at(a, h * hoop) for a in near]
        draw.line(band, fill=tint(TUB_HOOP, 0.8), width=max(2, s))
        draw.line([(x, y - s * 0.5) for x, y in band], fill=tint(TUB_HOOP, 1.15), width=max(1, s // 2))
    draw.line([at(a, h) for a in angles + [angles[0]]], fill=tint(CUT_END, 0.9), width=s)
    lug(math.pi / 2)
    if dripping:
        keel = project(TROUGH_X[1], 0, KEEL_Z)
        draw.line([keel, at(math.pi, h * 0.6, 0.3)], fill=tint(DRIP, 1.0), width=max(1, s // 2))


def paint_vat(soil=None, tub="empty", quarter_turn=False):
    """The vat with soil ("dry", "wet", "spent" or None) in the bed and its tub at a TUB_LEVELS level."""
    global turned
    turned = quarter_turn
    side_wood, end_wood = (TURNED_SIDE_WOOD, TURNED_END_WOOD) if quarter_turn else (SIDE_WOOD, END_WOOD)
    inside_side, inside_end = (0.62, 0.8) if quarter_turn else (0.8, 0.62)
    rng = random.Random(VAT_SEED)
    layer = new_layer()

    draw = ImageDraw.Draw(layer)

    back, front = TROUGH_X
    width, keel = RIM_HALF_WIDTH, KEEL_HALF_WIDTH
    rim_back, rim_front = back - TROUGH_FLARE, front + TROUGH_FLARE

    def rim(x, y):
        return (x, y, RIM_Z)

    def bottom(x, y):
        return (x, y, KEEL_Z)

    far_post, left_post = (-POST_X, -POST_Y), (-POST_X, POST_Y)
    right_post, near_post = (POST_X, -POST_Y), (POST_X, POST_Y)

    # Back to front: what stands behind the trough first.
    paint_log(draw, rng, (*left_post, 3), (*far_post, 3), SILL_RADIUS, LOG)
    paint_log(draw, rng, (*far_post, 0), (*far_post, POST_HEIGHT), POST_RADIUS, LOG)
    paint_log(draw, rng, (-POST_X - 0.04, -POST_Y, RAIL_Z), (POST_X + 0.05, -POST_Y, RAIL_Z), RAIL_RADIUS, LOG)
    paint_log(draw, rng, (back, 0, 5), (front, 0, 5), SILL_RADIUS, CHARRED_LOG)

    paint_boards(draw, rng, (rim(rim_back, -width), rim(rim_front, -width)),
                 (bottom(back, -keel), bottom(front, -keel)), SIDE_BOARDS, INSIDE_WOOD, inside_side)
    paint_boards(draw, rng, (rim(rim_back, width), rim(rim_back, -width)),
                 (bottom(back, keel), bottom(back, -keel)), 4, INSIDE_WOOD, inside_end)
    if soil and soil in SOILS:
        paint_soil(draw, SOILS[soil])
    paint_boards(draw, rng, (rim(rim_back, width), rim(rim_front, width)),
                 (bottom(back, keel), bottom(front, keel)), SIDE_BOARDS, side_wood, 1.0)
    paint_boards(draw, rng, (rim(rim_front, width), bottom(front, keel)),
                 (rim(rim_front, -width), bottom(front, -keel)), END_BOARDS, end_wood, 1.0)
    for _ in range(26):
        z = rng.uniform(KEEL_Z + 8, RIM_Z - 3)
        up = (z - KEEL_Z) / (RIM_Z - KEEL_Z)
        half = (keel + (width - keel) * up) * 0.7
        x, y = project(front + TROUGH_FLARE * up, rng.uniform(-half, half), z)
        draw.line([(x, y), (x + rng.uniform(1, 4) * SUPERSAMPLE, y - rng.uniform(0, 1) * SUPERSAMPLE)], fill=tint(DUST, 0.8), width=max(1, SUPERSAMPLE // 2))

    # Battens down the near corners, then the rim, so the trough reads as solid boards.
    for side in (width, -width):
        keel_side = keel if side > 0 else -keel
        paint_log(draw, rng, (rim_front, side, RIM_Z), (front, keel_side, KEEL_Z), BATTEN_RADIUS, LOG, cap=False)
    paint_log(draw, rng, (rim_back, width, RIM_Z), (back, keel, KEEL_Z), BATTEN_RADIUS, LOG, cap=False)
    paint_rim(draw, rng, rim_back, rim_front, width, side_wood, end_wood)

    ash = soil is not None and soil.startswith("ash")
    paint_tub(draw, TUB_LEVELS[tub], soil in ("wet", "ashwet"), POTASH if ash else None)

    # The charred prop along the near side, then the frame in front of the trough.
    paint_log(draw, rng, (back - 0.02, 0.34, 20), (front + 0.1, 0.27, 3), SILL_RADIUS, CHARRED_LOG)
    paint_log(draw, rng, (*left_post, 0), (*left_post, POST_HEIGHT - 12), POST_RADIUS, LOG)
    paint_log(draw, rng, (*right_post, 3), (*near_post, 3), SILL_RADIUS, LOG)
    paint_log(draw, rng, (*right_post, 0), (*right_post, POST_HEIGHT), POST_RADIUS, LOG)
    paint_log(draw, rng, (POST_X - 0.02, POST_Y - 0.04, 4), (POST_X - 0.14, POST_Y - 0.04, 34), RAIL_RADIUS, LOG)
    paint_log(draw, rng, (*near_post, 0), (*near_post, POST_HEIGHT + 6), POST_RADIUS, LOG)
    paint_log(draw, rng, (-POST_X - 0.05, POST_Y, RAIL_Z), (POST_X + 0.05, POST_Y, RAIL_Z + 3), RAIL_RADIUS, LOG)
    turned = False
    return weather(shrink(layer), VAT_SEED, VAT_WEATHER)


def paint_look(name, face):
    """A VAT_LOOKS tile: "soil:tub" for a facing."""
    soil, tub = name.split(":")
    if soil == "ashnone":
        return paint_vat("ashnone", tub, quarter_turn=(face == "S"))
    return paint_vat(None if soil == "none" else soil, tub, quarter_turn=(face == "S"))


def paint_rim(draw, rng, back, front, half_width, side_wood, end_wood):
    """The thickness of the boards along the top of the trough, so they don't read as thin sheets."""
    t = RIM_THICKNESS
    bands = [(back, -half_width, front, -half_width + t), (back, -half_width, back + t, half_width),
             (back, half_width - t, front, half_width), (front - t, -half_width, front, half_width)]
    for x0, y0, x1, y1 in bands:
        corners = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
        draw.polygon([project(x, y, RIM_Z) for x, y in corners], fill=tint(RIM_TOP, rng.uniform(0.94, 1.06)))
        for _ in range(16):
            u, v = rng.random(), rng.random()
            x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * v
            dx, dy = ((x1 - x0) * 0.2, 0) if x1 - x0 > y1 - y0 else (0, (y1 - y0) * 0.2)
            draw.line([project(x, y, RIM_Z), project(min(x + dx, x1), min(y + dy, y1), RIM_Z)], fill=tint(RIM_TOP, rng.choice(BOARD_GRAIN)), width=max(1, SUPERSAMPLE // 2))
    for first, second, wood in (((back, half_width), (front, half_width), side_wood), ((front, half_width), (front, -half_width), end_wood)):
        draw.polygon([project(*first, RIM_Z), project(*second, RIM_Z), project(*second, RIM_Z - RIM_LIP), project(*first, RIM_Z - RIM_LIP)], fill=tint(wood, 0.82))
        draw.line([project(*first, RIM_Z - RIM_LIP), project(*second, RIM_Z - RIM_LIP)], fill=BOARD_SEAM + (255,), width=max(1, SUPERSAMPLE // 2))
    for first, second in (((back, -half_width), (front, -half_width)), ((back, half_width - t), (front, half_width - t)), ((front - t, -half_width), (front - t, half_width))):
        draw.line([project(*first, RIM_Z), project(*second, RIM_Z)], fill=BOARD_SEAM + (255,), width=max(1, SUPERSAMPLE // 2))


def floor_noise(rng, cells):
    """Smooth noise over the tile, 0 to 1, with blobs twice as wide as tall to lie flat on the floor."""
    small = Image.new("L", (cells, cells * TILE_H // TILE_W * 2))
    small.putdata([rng.randint(0, 255) for _ in range(small.width * small.height)])
    return small.resize((TILE_W, TILE_H), Image.BICUBIC)


def paint_patch(mask, worked=False, colours=None, grains=None, rim=None, seed=PATCH_SEED):
    """One tile of a deposit. Sides in mask have a neighbour, so the soil runs right to that edge and on into it.

    The other sides are ragged, but the raggedness fades out towards each end of a side, so the outline
    meets the next tile's at the same inset. Worked or not gives the same outline, so only the colour changes.
    colours (dark, light, grain), grains, rim (width, colour, soil border width) and seed paint a spring on the same outline instead.
    """
    rng = random.Random(seed + mask)
    outline, detail, mottle = floor_noise(rng, 6), floor_noise(rng, 26), floor_noise(rng, 11)
    if colours is None:
        colours = (WORKED_SOIL, WORKED_SOIL_LIGHT, WORKED_GRAIN) if worked else (MINERAL_SOIL, MINERAL_SOIL_LIGHT, SALT_GRAIN)
    if grains is None:
        grains = WORKED_GRAINS if worked else SALT_GRAINS
    dark, light, salt = colours
    count, grains = grains, set()
    for _ in range(count):
        x = int(FLOOR_MIDDLE[0] + rng.uniform(-FLOOR_HALF_W, FLOOR_HALF_W))
        y = int(FLOOR_MIDDLE[1] + rng.uniform(-FLOOR_HALF_H, FLOOR_HALF_H))
        grains.update({(x, y), (x + 1, y)} if rng.random() < 0.4 else {(x, y)})

    tile = Image.new("RGBA", (TILE_W, TILE_H), (0, 0, 0, 0))
    pixels = tile.load()
    for y in range(TILE_H):
        for x in range(TILE_W):
            speck = rng.uniform(0.94, 1.04)
            grain = detail.getpixel((x, y)) / 255
            shade = mottle.getpixel((x, y)) / 255 * 0.65 + grain * 0.35
            across, down = (x - FLOOR_MIDDLE[0]) / FLOOR_HALF_W, (y - FLOOR_MIDDLE[1]) / FLOOR_HALF_H
            tile_x, tile_y = (across + down) / 2, (down - across) / 2  # -0.5 to 0.5 across the floor diamond

            open_sides, joined = [], True
            for side, outward, along in ((SIDE_N, -tile_y, tile_x), (SIDE_E, tile_x, tile_y), (SIDE_S, tile_y, tile_x), (SIDE_W, -tile_x, tile_y)):
                if mask & side:
                    joined = joined and outward <= 0.5 + PATCH_SEAM
                else:
                    wander = (outline.getpixel((x, y)) / 255 - 0.5) * 2 * PATCH_RAGGED * math.cos(math.pi * min(0.5, abs(along)))
                    open_sides.append(0.5 - PATCH_INSET + wander - outward)
            if not joined:
                continue
            # A soft minimum, which rounds the corners where two open sides meet.
            edge = -math.log(sum(math.exp(-PATCH_ROUNDING * side) for side in open_sides)) / PATCH_ROUNDING if open_sides else 1.0
            if edge <= 0:
                continue
            colour = lerp(dark, light, min(1.0, max(0.0, (shade - 0.3) / 0.4)))
            alpha = min(1.0, edge * 28)  # solid, or the overlap on joined sides shows as a darker line
            if (x, y) in grains and edge > 0.03:  # inside the soil, so no grain floats on the grass
                colour, alpha, speck = salt, 1.0, 1.0
            if rim:
                ragged = (detail.getpixel((x, y)) / 255 - 0.5) * rim[0]
                if edge < rim[2] + ragged * 0.3:
                    colour = lerp(MINERAL_SOIL, MINERAL_SOIL_LIGHT, min(1.0, max(0.0, (shade - 0.3) / 0.4)))
                elif edge < rim[2] + rim[0] + ragged:
                    show = RIME_SHOW[0] + (RIME_SHOW[1] - RIME_SHOW[0]) * mottle.getpixel((x, y)) / 255
                    colour, speck = lerp(colour, rim[1], show * rng.uniform(0.8, 1.0)), rng.uniform(0.9, 1.02)
            pixels[x, y] = tuple(min(255, int(c * speck)) for c in colour) + (int(alpha * 255),)
    return tile


def paint_spring(mask, dry=False):
    """A spring tile: a pool of brine, or mud once drawn dry, inside a rim of salt, on the soil's outline for mask."""
    if dry:
        return paint_patch(mask, colours=(DRY_MUD, DRY_MUD_LIGHT, RIME), grains=DRY_GRAINS, rim=(DRY_RIM_WIDTH, RIME, SOIL_BORDER), seed=PATCH_SEED + 100)
    return paint_patch(mask, colours=(POOL, POOL_LIGHT, POOL_LIGHT), grains=POOL_GLINTS, rim=(RIM_WIDTH, RIME, SOIL_BORDER), seed=PATCH_SEED + 100)


def retint_bag(image):
    """Turns the Sugar bag's blues and pinks to BAG_BAND and BAG_PRINT, keeping their light and dark."""
    result = image.copy()
    pixels = result.load()
    for y in range(result.height):
        for x in range(result.width):
            r, g, b, a = pixels[x, y]
            light = max(r, g, b) / 225
            if b - r > 12 and (b - r) / b > 0.16:  # the paper is pale blue too, but far less saturated
                pixels[x, y] = tint(BAG_BAND, light)[:3] + (a,)
            elif r - g > 28:
                pixels[x, y] = tint(BAG_PRINT, light)[:3] + (a,)
    return result


def print_word(image, word, box):
    """Prints word in the pixel letters, scaled to the box as the model's UVs stretch it."""
    left, top, right, bottom = box
    letters = Image.new("RGBA", (len(word) * 4 - 1, 5), (0, 0, 0, 0))
    for index, letter in enumerate(word):
        for row, line in enumerate(LETTERS[letter]):
            for column, cell in enumerate(line):
                if cell == "1":
                    letters.putpixel((index * 4 + column, row), BAG_PRINT + (255,))
    image.alpha_composite(letters.resize((right - left + 1, bottom - top + 1), Image.BILINEAR), (left, top))


def paint_salt_bag_texture(texture):
    """Retints the Sugar texture and swaps both SUGAR labels for SALT."""
    bag = retint_bag(texture)
    draw = ImageDraw.Draw(bag)
    draw.ellipse(BAG_LABEL, fill=BAG_PAPER + (255,))
    draw.rectangle(BAG_SMALL_LABEL, fill=bag.getpixel((BAG_SMALL_LABEL[0] - 2, BAG_SMALL_LABEL[1] - 2)))
    left, top, right, bottom = BAG_LABEL
    print_word(bag, "SALT", (left + 3, (top + bottom) // 2 - 6, right - 3, (top + bottom) // 2 + 6))
    print_word(bag, "SALT", (BAG_SMALL_LABEL[0] + 1, BAG_SMALL_LABEL[1] + 2, BAG_SMALL_LABEL[2] - 1, BAG_SMALL_LABEL[3] - 2))
    return bag


def recolour(image, is_fluid, colour, solid):
    """Repaints the fluid pixels in colour, keeping their light and dark unless the contents are solid."""
    return pzart.recolour(image, is_fluid, colour, solid, random.Random(VAT_SEED), SOLID_SPECKS)


def paint_salt_icon():
    """A low, lumpy heap of salt with a dark outline."""
    rng = random.Random(SALT_PILE_SEED)
    size, centre, half = ICON_SIZE, 15.5, 14.5
    lumps = [(9, 3.0, 2.5), (15, 3.5, 4.5), (21, 3.0, 2.0), (26, 2.5, 1.0), (5, 2.0, 0.8)]
    patches = {(x, y): rng.random() ** 2.5 for x in range(size) for y in range(size)}

    def top(x):
        across = abs(x - centre) / half
        return 22 - 8 * (1 - across ** 1.7) - sum(h * math.exp(-((x - c) / w) ** 2) for c, w, h in lumps)

    def bottom(x):
        return 25 - 3 * ((x - centre) / half) ** 2 + rng.choice((0, 0, 1))

    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pixels = icon.load()
    for x in range(1, size - 1):
        high, low = int(top(x)), int(bottom(x))
        for y in range(high, low + 1):
            light = 1.0 - 0.08 * max(0.0, (x - centre) / half) - 0.1 * (y - high) / max(1, low - high)
            pixels[x, y] = tint(lerp(SALT, SALT_SHADOW, patches[x // 2, y // 2]), light)

    outlined = icon.copy()
    edges = outlined.load()
    for y in range(size):
        for x in range(size):
            neighbours = ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))
            if pixels[x, y][3] and any(not 0 <= a < size or not 0 <= b < size or pixels[a, b][3] == 0 for a, b in neighbours):
                edges[x, y] = SALT_OUTLINE + (255,)
    return outlined


def paint_salt_texture():
    """Coarse white grains with a few greyer ones, for vanilla's Poultice mesh."""
    rng = random.Random(SALT_PILE_SEED)
    size = SALT_TEXTURE_SIZE
    texture = Image.new("RGBA", (size, size))
    pixels = texture.load()
    for y in range(size):
        for x in range(size):
            pixels[x, y] = tint(lerp(SALT, SALT_SHADOW, rng.random() ** 2.5), rng.uniform(0.92, 1.08))
    return texture


def paint_empty_shaker_icon(icon):
    """Vanilla's shaker with the salt gone: the cap, outline and highlights stay, and the glass shows through."""
    art = icon.convert("RGBA")
    empty = art.copy()
    for y in range(art.height):
        for x in range(art.width):
            r, g, b, a = art.getpixel((x, y))
            in_cap = y < SHAKER_CAP_EDGE[0] + (x - SHAKER_CAP_EDGE[1]) * SHAKER_CAP_SLOPE
            if a == 0 or in_cap or max(r, g, b) < SHAKER_OUTLINE or min(r, g, b) >= SHAKER_HIGHLIGHT or b > r + 10:
                continue
            empty.putpixel((x, y), SHAKER_GLASS)
    return empty


def paint_empty_shaker_texture(texture):
    """Fills the salt in vanilla's shaker texture with the bare glass above it."""
    art = texture.convert("RGBA")
    left, top, right, bottom = SHAKER_GLASS_SAMPLE
    glass = art.crop(SHAKER_GLASS_SAMPLE).resize((1, 1), Image.BOX).getpixel((0, 0))
    painted = art.copy()
    painted.paste(glass, SHAKER_SALT_AREA)
    return painted


def write_textures(folder, game):
    folder.mkdir(parents=True, exist_ok=True)
    icons = pzart.extract_sprites(game / "media/texturepacks/UI2.pack", {"Item_MetalBucket", "Item_MetalBucket_Water"})
    empty, water = icons["Item_MetalBucket"], icons["Item_MetalBucket_Water"]
    models = game / "media/textures/WorldItems"
    texture = Image.open(models / "BucketFullWater_New.png").convert("RGBA")
    mask = Image.open(models / "BucketFullWater_NewFLUIDTINT.png").convert("RGBA")
    for name, (colour, solid) in BUCKET_CONTENTS.items():
        recolour(water, lambda x, y: empty.getpixel((x, y)) != water.getpixel((x, y)), colour, solid).save(folder / f"Item_{name}.png")
        recolour(texture, lambda x, y: mask.getpixel((x, y))[3] > 0, colour, solid).save(folder / f"{name}Model.png")

    paint_salt_icon().save(folder / "Item_LooseSalt.png")
    paint_salt_texture().save(folder / "EvaporatedSaltModel.png")
    retint_bag(pzart.extract_old_sprite(game / "media/texturepacks/UI.pack", "Item_Sugar")).save(folder / "Item_BagOfSalt.png")
    paint_salt_bag_texture(Image.open(models / "Sugar.png").convert("RGBA")).save(folder / "SaltBagModel.png")
    shaker = pzart.extract_sprites(game / "media/texturepacks/UI2.pack", {"Item_Salt"})["Item_Salt"]
    paint_empty_shaker_icon(shaker).save(folder / "Item_ShakerEmpty.png")
    paint_empty_shaker_texture(Image.open(models / "SaltPepper.png")).save(folder / "ShakerEmptyModel.png")


def soap_spot(look, slot, face):
    """A frame spot's soap tile: look 0 curing, 1 cured; slot 0 to 7; face 0 S, 1 E."""
    import soap_rack_art
    return SOAP_SPOTS + (look * len(soap_rack_art.rack.SLOTS) + slot) * SOAP_FACES + face


def lua_tiles():
    prefix = TILESET + "_"
    vats = [prefix + str(tiles[0]) for tiles in VAT_TILES.values()]
    return {
        "PREFIX": prefix,
        "SHEETS": [{"prefix": prefix, "tiles": COLUMNS * ROWS}],
        "STATIONS": vats,
        "OUTDOOR": {name: True for name in vats},
        "PATCH": list(PATCH_TILES),
        "WORKED": list(WORKED_TILES),
        "SPRING": list(SPRING_TILES),
        "SPRING_DRY": list(SPRING_DRY_TILES),
        "VAT_LOOKS": VAT_LOOKS,
        "VAT_LOOK_SPRITES": [prefix + str(base + offset) for base in VAT_LOOKS.values() for offset in range(len(VAT_FACES))],
        "PAN_FACE_COUNT": len(PAN_FACES),
        "PAN_LOOKS": PAN_LOOKS,
        "PAN_SPRITES": [prefix + str(base + offset) for base in PAN_LOOKS.values() for offset in range(len(PAN_FACES))],
        "PAN_SURFACES": PAN_SURFACES,
        "SOAP_SPOTS": SOAP_SPOTS,
        "SOAP_LOOKS": 2,
        "FRAME_SPOTS": 8,
        "FACE_COUNT": SOAP_FACES,
    }


def soap_tiles():
    import soap_rack_art
    tiles = {}
    for face in range(SOAP_FACES):
        for look in range(len(soap_rack_art.LOOKS)):
            for slot in range(len(soap_rack_art.rack.SLOTS)):
                tiles[soap_spot(look, slot, face)] = soap_rack_art.spot_overlay(face, slot, look)
    return tiles


def main():
    default_game = Path.home() / ".local/share/Steam/steamapps/common/ProjectZomboid/projectzomboid"
    game = Path(sys.argv[1]) if len(sys.argv) > 1 else default_game
    media = Path(__file__).resolve().parent.parent / "42/media"
    pzart.write_lua_tiles(media, "TraditionalPreservationSalt", lua_tiles(), "tools/build_tileset.py")
    write_textures(media / "textures", game)
    # The soap icons (tools/soap_icons.py).
    import soap_icons
    soap_icons.write_icons(media / "textures")
    east, south = VAT_TILES["E"], VAT_TILES["S"]
    pan_tiles = {}
    for face in range(len(PAN_FACES)):
        for contents in pan_art.CONTENTS:
            for fire in pan_art.FIRES:
                pan_tiles[PAN_LOOKS[contents + fire] + face] = pan_art.paint_tile(contents, fire, face)
        for kind in pan_art.SURFACES:
            pan_tiles[PAN_SURFACES[kind] + face] = pan_art.paint_surface(kind, face)
    pzart.write_pack(media / "texturepacks" / f"{NAME}.pack", {
        east[0]: paint_vat(),
        east[1]: paint_vat("wet", "low"),
        east[2]: paint_vat("spent", "full"),
        south[0]: paint_vat(quarter_turn=True),
        south[1]: paint_vat("wet", "low", quarter_turn=True),
        south[2]: paint_vat("spent", "full", quarter_turn=True),
        **{base + offset: paint_look(name, face) for name, base in VAT_LOOKS.items() for offset, face in enumerate(VAT_FACES)},
        **{index: paint_patch(mask) for mask, index in enumerate(PATCH_TILES)},
        **{index: paint_patch(mask, worked=True) for mask, index in enumerate(WORKED_TILES)},
        **{index: paint_spring(mask) for mask, index in enumerate(SPRING_TILES)},
        **{index: paint_spring(mask, dry=True) for mask, index in enumerate(SPRING_DRY_TILES)},
        **pan_tiles,
        **soap_tiles(),
    }, NAME, TILESET, PAGE_SIZE)
    pzart.write_tiles(media / f"{NAME}.tiles", [(TILESET, COLUMNS, ROWS)], TILE_PROPS)
    pzart.write_build_icon(paint_vat(quarter_turn=True), media / "textures" / "Item_LeachingVat.png")
    # The salt pan: the item and its status rows, and the Stone Hearth (Salt Pan) out, lit and banked (Info, Bank, Stoke).
    for contents in ("Empty", "Brine", "Crust"):
        pan_art.paint_icon(contents).save(media / "textures" / f"Item_TPSaltPan{'' if contents == 'Empty' else contents}.png")
    pzart.write_build_icon(pan_tiles[PAN_LOOKS["Empty"]], media / "textures" / "Item_TPStoneHearthSaltPan.png")
    for fire in ("Lit", "Banked"):
        pzart.write_build_icon(pan_tiles[PAN_LOOKS["Empty" + fire]], media / "textures" / f"Item_TPStoneHearthSaltPan{fire}.png",
                               pan_art.B.MENU_ICON)
    # The mod list shows a working vat: wet soil and a full tub of brine. The LTP Bridge's adds a Bag of Salt.
    finished = paint_vat("wet", "full", quarter_turn=True)
    pzart.write_mod_icon(finished, media.parent / "icon.png")
    pzart.write_mod_icon(finished, media.parent.parent.parent / "TraditionalPreservationSaltLTP" / "42" / "icon.png",
                   Image.open(media / "textures" / "Item_BagOfSalt.png").convert("RGBA"))


if __name__ == "__main__":
    main()
