"""Soap curing on TP Core's Drying Frame (its tools/rack_tiles.py), look A of the approved mock
WIP/TPCore/art/soap_mock.png (user, session 104): at each of the frame's spots a short board laid along the rail with
three bars on it, in LOOKS: curing (tan, the curd's colour, a little dark with damp) and cured (paler, dry).
"""
import sys
from pathlib import Path

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "TraditionalPreservationCore" / "tools"))
import pzart  # noqa: E402
import rack_tiles as rack  # noqa: E402

BOARD, BOARD_EDGE = (150, 110, 70), (100, 70, 44)
CURING = [(170, 140, 92), (198, 168, 116)]
CURED = [(206, 186, 146), (230, 214, 180)]
LOOKS = [CURING, CURED]   # a spot's look: 0 curing, 1 cured


def spot_overlay(face_index, slot, look):
    """One frame spot at a look (0 curing, 1 cured), face 0 S, 1 E: a board along the rail, three bars on it."""
    face = rack.FACES[face_index]
    bar_side, bar_top = LOOKS[look]
    rail_z, t = rack.SLOTS[slot]
    along = -rack.FRAME_HALF_LENGTH + 2 * rack.FRAME_HALF_LENGTH * t
    layer = rack.new_layer()
    draw = ImageDraw.Draw(layer)
    half, wide = 0.1, 0.06
    z = rail_z + 2
    corners = [rack.rail_point(face, along + a, c, z) for a, c in ((-half, -wide), (half, -wide), (half, wide), (-half, wide))]
    draw.polygon(rack.scaled(corners), fill=BOARD + (255,))
    edge = [corners[3], corners[2], (corners[2][0], corners[2][1] + 1.2), (corners[3][0], corners[3][1] + 1.2)]
    draw.polygon(rack.scaled(edge), fill=BOARD_EDGE + (255,))
    for k in (-0.06, 0.0, 0.06):
        x, y = rack.rail_point(face, along + k, 0.0, z + 3)
        draw.rectangle(rack.scaled([(x - 1.3, y - 1.0), (x + 1.3, y + 1.4)]), fill=bar_side + (255,))
        draw.rectangle(rack.scaled([(x - 1.3, y - 1.0), (x + 1.3, y - 0.2)]), fill=bar_top + (255,))
    return pzart.shrink(layer)
