"""Houses, walls, shops, workplaces and what stands in the cave.

Roofs and cloth take the first color of the game, walls the second. The front is -Y.
"""
import math
import random

from kit import KEEP, MAIN, SECOND, Model, ball, blade, box, cone, gray, plate, ring, rock, tube, turned

BEAM = "#5a3d28"
PLANK = "#8a623d"
LIGHT_WOOD = "#b08250"
STONE = "#8b8792"
IRON = "#565b67"
STEEL = "#b9c0cc"
GOLD = "#e2ae45"
GLASS = "#ffd98a"
DARK = "#1b1720"


def put(m, shape, color, **more):
    more.setdefault("smooth", 35.0)
    return m.add(shape, color, None, **more)


def window(m, x, y, z, turn=0.0, wide=0.5, high=0.6):
    """A frame with light behind it, looking to the front before it is turned."""
    def at(shape):
        return shape.at(0, 0, z).rot(0, 0, 0).rot(0, 0, turn).at(x, y, 0)
    put(m, at(box(wide, 0.08, high, 0.015)), BEAM)
    put(m, at(box(wide - 0.14, 0.1, high - 0.14, 0.01)), GLASS, glow=0.75, shade=0.0)
    put(m, at(box(0.045, 0.12, high - 0.1, 0.008)), BEAM)
    put(m, at(box(wide - 0.1, 0.12, 0.045, 0.008)), BEAM)
    put(m, at(box(wide + 0.1, 0.16, 0.06, 0.015).at(0, -0.03, -high / 2)), PLANK)
    for s in (-1, 1):
        put(m, at(box(0.18, 0.05, high, 0.01).rot(0, 0, 14 * s).at(s * (wide / 2 + 0.1), -0.05, 0)), gray(0.7), tint=MAIN)


def door(m, x, y, turn=0.0, high=1.5, wide=0.85):
    def at(shape):
        return shape.rot(0, 0, turn).at(x, y, 0)
    put(m, at(box(wide + 0.24, 0.12, high + 0.14, 0.02).at(0, 0, high / 2 + 0.06)), BEAM)
    for i in range(4):
        put(m, at(box(wide / 4 - 0.015, 0.1, high, 0.012).at(-wide / 2 + wide / 8 + wide / 4 * i, -0.05, high / 2)), PLANK if i % 2 else "#7b5535")
    for z in (0.35, high - 0.35):
        put(m, at(box(wide * 0.9, 0.05, 0.07, 0.01).at(0, -0.11, z)), IRON, metal=1.0)
    put(m, at(ball(0.045, None, None, 7, 5).at(wide * 0.32, -0.13, high * 0.5)), GOLD, metal=1.0)
    put(m, at(box(wide + 0.3, 0.42, 0.12, 0.03).at(0, -0.24, 0.06)), STONE)


def gable(m, x, y, z, wide, deep, rise, over=0.28, turn=0.0, rows=5, seed=1):
    """A roof of boards in rows. The ridge runs along x before it is turned."""
    rng = random.Random(seed)
    half = deep / 2 + over
    slope = math.hypot(half, rise * (half / (deep / 2)))
    tilt = math.degrees(math.atan2(rise, deep / 2))
    top = z + rise
    for side in (-1, 1):
        for row in range(rows):
            # From the edge up, each row lies on the one below.
            down = slope * (1 - (row + 0.5) / rows)
            count = max(int(wide / 0.62), 3)
            long = (wide + over * 2) / count
            for i in range(count):
                board = box(long - 0.03, slope / rows + 0.1, 0.085, 0.0)
                board = board.rot(tilt - 4 if side < 0 else 4 - tilt)
                away = down * math.cos(math.radians(tilt)) * side
                low = top - down * math.sin(math.radians(tilt))
                put(m, board.at(-(wide / 2 + over) + long * (i + 0.5), -away * -1, low + 0.06).rot(0, 0, turn).at(x, y, 0), gray(rng.uniform(0.84, 1.08) * (0.9 + 0.03 * row)), tint=MAIN, shade=0.1)
    put(m, tube([(-(wide / 2 + over + 0.04), 0, top + 0.1), (wide / 2 + over + 0.04, 0, top + 0.1)], [0.1, 0.1], 7).rot(0, 0, turn).at(x, y, 0), gray(0.62), tint=MAIN)
    for end in (-1, 1):
        ex = end * (wide / 2 - 0.02)
        from kit import Shape
        from mathutils import Vector
        d, t = deep / 2, 0.06
        wall = [Vector(v) for v in ((ex - t, -d, z), (ex - t, d, z), (ex - t, 0, top), (ex + t, -d, z), (ex + t, d, z), (ex + t, 0, top))]
        put(m, Shape(wall, [(0, 2, 1), (3, 4, 5), (0, 3, 5, 2), (1, 2, 5, 4), (0, 1, 4, 3)]).rot(0, 0, turn).at(x, y, 0), gray(0.98), tint=SECOND)
        for s in (-1, 1):
            a, b = (end * (wide / 2 + over * 0.86), s * (d + over), z - rise * over / d), (end * (wide / 2 + over * 0.86), 0, top)
            put(m, tube([a, b], [0.065, 0.065], 4).rot(0, 0, turn).at(x, y, 0), BEAM)
        put(m, box(0.07, 0.09, rise * 0.8, 0.01).at(ex + end * t, 0, z + rise * 0.4).rot(0, 0, turn).at(x, y, 0), BEAM)


def timber(m, x, y, z, wide, deep, high, light=1.0, posts=4):
    """Plaster between dark beams."""
    put(m, box(wide, deep, high, 0.03).at(x, y, z + high / 2), gray(light), tint=SECOND)
    for sx in (-1, 1):
        for sy in (-1, 1):
            put(m, box(0.16, 0.16, high, 0.02).at(x + sx * (wide / 2 - 0.03), y + sy * (deep / 2 - 0.03), z + high / 2), BEAM)
    for level in (z + 0.06, z + high - 0.07):
        for sy in (-1, 1):
            put(m, box(wide, 0.1, 0.13, 0.015).at(x, y + sy * (deep / 2 + 0.01), level), BEAM)
        for sx in (-1, 1):
            put(m, box(0.1, deep, 0.13, 0.015).at(x + sx * (wide / 2 + 0.01), y, level), BEAM)
    for i in range(1, posts):
        put(m, box(0.1, 0.08, high, 0.01).at(x - wide / 2 + wide * i / posts, y - deep / 2 - 0.005, z + high / 2), BEAM)
        put(m, box(0.1, 0.08, high, 0.01).at(x - wide / 2 + wide * i / posts, y + deep / 2 + 0.005, z + high / 2), BEAM)
    for sx in (-1, 1):
        put(m, box(0.08, 0.1, high * 1.05, 0.01).rot(34 * sx).at(x + sx * (wide / 2 + 0.005), y + deep * 0.25 * sx, z + high / 2), BEAM)


def courses(m, x, y, wide, deep, high, seed=1, color=STONE, tint=KEEP):
    """Walls of big stones with a few that stick out."""
    rng = random.Random(seed)
    put(m, box(wide, deep, high, 0.05).at(x, y, high / 2), color if tint == KEEP else gray(0.86), tint=tint)
    for i in range(int((wide + deep) * high * 1.5)):
        on_side = rng.random() < deep / (wide + deep)
        w, h = rng.uniform(0.3, 0.5), rng.uniform(0.16, 0.26)
        z = rng.uniform(0.12, max(high - 0.16, 0.13))
        s = rng.choice((-1, 1))
        if on_side:
            shape = box(0.08, w, h, 0.025).at(x + s * (wide / 2 + 0.005), y + rng.uniform(-0.5, 0.5) * (deep - w), z)
        else:
            shape = box(w, 0.08, h, 0.025).at(x + rng.uniform(-0.5, 0.5) * (wide - w), y + s * (deep / 2 + 0.005), z)
        light = rng.uniform(0.8, 1.16)
        put(m, shape, gray(light if tint != KEEP else 0.52 * light), tint=tint)


def chimney(m, x, y, z, high=1.1):
    put(m, box(0.44, 0.44, high, 0.03).at(x, y, z + high / 2), STONE)
    put(m, box(0.56, 0.56, 0.14, 0.03).at(x, y, z + high), "#6f6b76")
    put(m, box(0.3, 0.3, 0.06, 0.01).at(x, y, z + high + 0.08), DARK)


def houses():
    """Made for 5.2 wide and 4 deep. The game stretches them a little to fit."""
    # A cottage.
    m = Model("house_a")
    courses(m, 0, 0, 5.0, 3.8, 0.55, 3)
    timber(m, 0, 0, 0.5, 4.8, 3.6, 1.7)
    gable(m, 0, 0, 2.2, 4.8, 3.6, 1.7, 0.34, 0, 6, 2)
    door(m, -0.9, -1.84)
    window(m, 0.55, -1.86, 1.35)
    window(m, 1.65, -1.86, 1.35)
    window(m, 2.44, 0.2, 1.35, 90)
    window(m, -2.44, 0.2, 1.35, -90)
    chimney(m, 1.5, 0.8, 2.6, 1.7)
    # A box with flowers and a lamp by the door.
    put(m, box(1.5, 0.22, 0.2, 0.03).at(1.1, -2.0, 0.86), PLANK)
    for i in range(6):
        put(m, rock(0.11, 0.1, 0.1, 0.1, i).at(0.52 + 0.23 * i, -2.0, 1.02), ("#d8574a", "#5b9a42", "#f1c550")[i % 3], sway=0.02)
    lamp(m, -1.65, -1.98, 1.55)
    m.export("places")
    # Two floors, the upper one wider.
    m = Model("house_b")
    courses(m, 0, 0, 4.7, 3.5, 1.9, 7, tint=SECOND)
    timber(m, 0, -0.08, 1.9, 5.1, 3.9, 1.6, 1.0, 5)
    for i in range(6):
        put(m, box(0.14, 0.5, 0.14, 0.02).at(-2.25 + 0.9 * i, -1.86, 1.84), BEAM)
    gable(m, 0, -0.08, 3.5, 5.1, 3.9, 1.9, 0.34, 0, 6, 5)
    door(m, 0.85, -1.8)
    window(m, -0.95, -1.8, 1.1)
    for x in (-1.55, 0.0, 1.55):
        window(m, x, -2.08, 2.65)
    window(m, 2.6, 0.0, 2.65, 90)
    window(m, -2.6, 0.0, 2.65, -90)
    chimney(m, -1.6, 0.9, 3.9, 1.9)
    put(m, box(0.7, 0.06, 0.45, 0.02).at(1.95, -2.35, 1.6), PLANK)
    put(m, box(0.06, 0.5, 0.06, 0.01).at(1.95, -2.1, 1.9), IRON, metal=1.0)
    lamp(m, 0.1, -1.94, 1.5)
    m.export("places")
    # A hall with a wing to the front.
    m = Model("house_c")
    courses(m, 0, 0.35, 5.0, 3.1, 2.1, 11, tint=SECOND)
    gable(m, 0, 0.35, 2.1, 5.0, 3.1, 1.7, 0.3, 0, 5, 8)
    courses(m, 1.15, -0.95, 2.1, 1.7, 2.1, 13, tint=SECOND)
    gable(m, 1.15, -0.7, 2.1, 2.3, 2.1, 1.3, 0.24, 90, 4, 9)
    door(m, 1.15, -1.84)
    window(m, -1.55, -1.22, 1.25)
    window(m, -0.55, -1.22, 1.25, 0, 0.42)
    window(m, 1.15, -1.98, 2.5, 0, 0.42, 0.5)
    chimney(m, -1.7, 1.0, 2.4, 1.8)
    for i in range(3):
        put(m, tube([(-2.1 + 0.3 * i, -1.5, 0.14), (-2.1 + 0.3 * i, -1.1, 0.14)], [0.14, 0.14], 7), LIGHT_WOOD)
    put(m, tube([(-1.95, -1.5, 0.38), (-1.95, -1.1, 0.38)], [0.14, 0.14], 7), LIGHT_WOOD)
    put(m, tube([(-1.65, -1.5, 0.38), (-1.65, -1.1, 0.38)], [0.14, 0.14], 7), LIGHT_WOOD)
    m.export("places")
    # Round ones, 4 wide.
    m = Model("house_round")
    put(m, turned([(1.95, 0), (1.95, 0.5), (1.85, 0.55), (1.8, 2.3), (0, 2.3)], 14), gray(1), tint=SECOND)
    stones_around(m, 1.9, 0.3, 14, 3, 0.34)
    stones_around(m, 1.84, 1.1, 9, 5, 0.3)
    stones_around(m, 1.83, 1.8, 9, 6, 0.28)
    put(m, ring(1.84, 0.09, 14, 5).at(0, 0, 2.25), BEAM)
    for i, (z, r, high) in enumerate(((2.2, 2.35, 1.0), (2.85, 1.72, 0.95), (3.45, 1.1, 1.3))):
        put(m, turned([(0.1, high), (r * 0.62, high * 0.45), (r, 0.02), (r * 0.96, -0.08), (r * 0.5, 0.1)][::-1], 14).at(0, 0, z), gray(0.9 + 0.08 * i), tint=MAIN, smooth=24.0)
    put(m, tube([(0, 0, 4.6), (0, 0, 5.1)], [0.05, 0.03], 6), GOLD, metal=1.0)
    put(m, ball(0.1, None, None, 8, 6).at(0, 0, 5.05), GOLD, metal=1.0)
    door(m, 0, -1.83)
    window(m, 1.34, -1.24, 1.35, 46)
    window(m, -1.34, -1.24, 1.35, -46)
    lamp(m, 0.8, -1.84, 1.55)
    m.export("places")
    # A small tower with six sides.
    m = Model("house_hex")
    put(m, turned([(2.0, 0), (2.0, 0.45), (1.86, 0.5), (1.86, 3.0), (0, 3.0)], 6), gray(0.95), tint=SECOND, smooth=15.0)
    for i in range(6):
        a = math.radians(60 * i)
        put(m, tube([(math.cos(a) * 1.86, math.sin(a) * 1.86, 0.4), (math.cos(a) * 1.86, math.sin(a) * 1.86, 3.0)], [0.1, 0.1], 5), BEAM)
    for z in (1.75, 2.95):
        put(m, turned([(1.8, 0), (1.95, 0), (1.95, 0.13), (1.8, 0.13)], 6).at(0, 0, z), BEAM, smooth=15.0)
    for i, (z, r, high) in enumerate(((3.0, 2.4, 1.05), (3.75, 1.65, 1.0), (4.45, 0.95, 1.3))):
        put(m, turned([(r * 0.5, 0.1), (r * 0.96, -0.08), (r, 0.02), (r * 0.6, high * 0.48), (0.03, high)], 6).at(0, 0, z), gray(0.92 + 0.08 * i), tint=MAIN, smooth=15.0)
    put(m, ball(0.11, None, None, 8, 6).at(0, 0, 5.8), GOLD, metal=1.0)
    door(m, 0, -1.64)
    window(m, 0, -1.68, 2.4)
    for s in (-1, 1):
        window(m, 1.44 * s, -0.83, 2.4, 60 * s)
        window(m, 1.44 * s, -0.83, 1.15, 60 * s)
    m.export("places")


def stones_around(m, r, z, count, seed, size):
    rng = random.Random(seed)
    for i in range(count):
        a = 360 * (i + rng.uniform(-0.2, 0.2)) / count
        put(m, box(size * rng.uniform(0.9, 1.3), 0.1, size * 0.62, 0.03).at(0, -r, z + rng.uniform(-0.12, 0.12)).rot(0, 0, a), gray(rng.uniform(0.8, 1.12)), tint=SECOND)


def lamp(m, x, y, z):
    put(m, box(0.05, 0.22, 0.05, 0.01).at(x, y + 0.08, z + 0.2), IRON, metal=1.0)
    put(m, box(0.16, 0.16, 0.2, 0.03).at(x, y, z), "#ffc766", glow=1.0, shade=0.0)
    put(m, cone(0.14, 0.12, 0.02, 4).rot(0, 0, 45).at(x, y, z + 0.1), IRON, metal=1.0)
    put(m, box(0.2, 0.2, 0.04, 0.01).at(x, y, z - 0.12), IRON, metal=1.0)


def walls():
    """3 long, along x."""
    m = Model("wall")
    courses(m, 0, 0, 3.02, 0.62, 1.65, 17, tint=SECOND)
    put(m, box(3.04, 0.76, 0.16, 0.03).at(0, 0, 1.68), gray(1.1), tint=SECOND)
    for i in range(4):
        put(m, box(0.44, 0.7, 0.34, 0.04).at(-1.13 + 0.755 * i, 0, 1.9), gray(0.95 if i % 2 else 1.05), tint=SECOND)
    put(m, box(3.04, 0.78, 0.2, 0.04).at(0, 0, 0.1), gray(0.75), tint=SECOND)
    m.export("places")
    m = Model("tower")
    put(m, turned([(0.95, 0), (0.95, 0.25), (0.82, 0.35), (0.78, 2.3), (0.98, 2.55), (0.98, 2.85), (0, 2.85)], 10), gray(0.92), tint=SECOND, smooth=20.0)
    for z, n, k in ((0.7, 7, 21), (1.25, 7, 22), (1.8, 7, 23)):
        stones_around(m, 0.79, z, n, k, 0.3)
    for i in range(7):
        put(m, box(0.3, 0.24, 0.34, 0.03).at(0, -0.86, 3.0).rot(0, 0, 360 * i / 7), gray(1.05), tint=SECOND)
    put(m, turned([(0.5, 0.0), (0.84, -0.06), (0.86, 0.02), (0.5, 0.55), (0.03, 1.25)], 8).at(0, 0, 3.22), gray(1), tint=MAIN, smooth=20.0)
    for i in range(4):
        a = math.tau * i / 4 + 0.785
        put(m, box(0.1, 0.1, 0.5, 0.01).at(math.cos(a) * 0.6, math.sin(a) * 0.6, 3.05), BEAM)
    put(m, box(0.16, 0.1, 0.5, 0.02).at(0, -0.8, 1.6), DARK)
    m.export("places")


def banner(m, x, y, z, wide=0.5, long=1.2, name=None):
    cloth = plate([(-wide / 2, 0), (wide / 2, 0), (wide / 2, -long), (0, -long - 0.22), (-wide / 2, -long)], 0.03, 0.0)
    put(m, cloth.at(x, y, z), gray(1), tint=MAIN, sway=0.03)
    put(m, box(wide + 0.02, 0.034, 0.08, 0.0).at(x, y, z - 0.09), GOLD, sway=0.03)
    put(m, turned([(0.0, 0), (wide * 0.27, 0.0), (wide * 0.27, 0.02), (0, 0.02)], 10).rot(90).at(x, y - 0.01, z - long * 0.45), "#f6efe0", sway=0.03)
    put(m, turned([(0.0, 0), (wide * 0.17, 0.0), (wide * 0.17, 0.035), (0, 0.035)], 10).rot(90).at(x, y - 0.01, z - long * 0.45), gray(0.7), tint=MAIN, sway=0.03)


def town():
    m = Model("banner")
    put(m, tube([(0, 0, 0), (0, 0, 2.7)], [0.06, 0.045], 7), BEAM)
    put(m, box(0.8, 0.06, 0.06, 0.01).at(0, -0.04, 2.5), BEAM)
    put(m, turned([(0.16, 0), (0.18, 0.05), (0.1, 0.16), (0, 0.17)], 8), STONE)
    put(m, cone(0.07, 0.22, around=6).at(0, 0, 2.68), GOLD, metal=1.0)
    banner(m, 0, -0.09, 2.48)
    m.export("places")
    # The big flag of a stronghold.
    m = Model("flag")
    m.use("pole")
    put(m, turned([(0.62, 0), (0.6, 0.16), (0.42, 0.2), (0.4, 0.36), (0.16, 0.42), (0, 0.42)], 10), STONE, smooth=20.0)
    put(m, tube([(0, 0, 0.3), (0, 0, 4.3)], [0.085, 0.055], 8), BEAM)
    put(m, ball(0.12, None, None, 8, 6).at(0, 0, 4.36), GOLD, metal=1.0)
    m.use("cloth")
    for i in range(6):
        put(m, box(0.315, 0.035, 1.15 - 0.06 * i, 0.0).at(0.2 + 0.3 * i, 0.05 * math.sin(i * 1.1), 3.55).bend(lambda v: v), gray(1.06 if i % 2 else 0.95), tint=MAIN, sway=0.045)
    put(m, turned([(0.0, 0), (0.34, 0.0), (0.34, 0.1), (0, 0.1)], 12).rot(90).at(0.95, 0.06, 3.55), "#f6efe0", sway=0.045)
    put(m, turned([(0.0, 0), (0.2, 0.0), (0.2, 0.16), (0, 0.16)], 12).rot(90).at(0.95, 0.09, 3.55), gray(0.66), tint=MAIN, sway=0.045)
    m.export("places")
    # For villages a well, for towns a fountain, for cities a hero of stone.
    m = Model("well")
    put(m, turned([(0.95, 0), (0.95, 0.75), (0.72, 0.75), (0.72, 0.4), (0, 0.4)], 12), STONE, smooth=20.0)
    for z, n, k in ((0.2, 10, 1), (0.52, 10, 2)):
        rng = random.Random(k)
        for i in range(n):
            put(m, box(0.42, 0.09, 0.24, 0.03).at(0, -0.94, z).rot(0, 0, 360 * (i + 0.5 * k) / n), gray(rng.uniform(0.2, 0.34)))
    put(m, turned([(0.0, 0), (0.72, 0.0), (0, 0.01)], 12).at(0, 0, 0.5), "#3f86b8", glow=0.15, metal=0.6)
    for s in (-1, 1):
        put(m, box(0.14, 0.14, 1.9, 0.02).at(s * 0.85, 0, 1.2), BEAM)
    put(m, tube([(-0.95, 0, 1.7), (0.95, 0, 1.7)], [0.07, 0.07], 7), PLANK)
    put(m, tube([(0.1, 0, 1.65), (0.1, 0, 1.05)], [0.014, 0.014], 4), "#c9b78c")
    put(m, turned([(0.13, 0), (0.16, 0.24), (0.13, 0.24), (0, 0.06)], 9).at(0.1, 0, 0.84), PLANK)
    gable(m, 0, 0, 2.05, 2.0, 1.5, 0.75, 0.14, 0, 3, 4)
    m.export("places")
    m = Model("fountain")
    put(m, turned([(1.6, 0), (1.62, 0.5), (1.72, 0.55), (1.72, 0.66), (1.42, 0.66), (1.4, 0.3), (0, 0.3)], 16), gray(1.25), tint=SECOND, smooth=20.0)
    put(m, turned([(0, 0), (1.42, 0), (0, 0.01)], 16).at(0, 0, 0.52), "#49a0d8", glow=0.25, metal=0.6)
    put(m, turned([(0.34, 0.3), (0.2, 0.55), (0.17, 1.2), (0.3, 1.32), (0.75, 1.5), (0.78, 1.6), (0.66, 1.6), (0, 1.5)], 12), gray(1.15), tint=SECOND, smooth=25.0)
    put(m, turned([(0, 0), (0.67, 0), (0, 0.01)], 12).at(0, 0, 1.57), "#6cc0ee", glow=0.3, metal=0.6)
    put(m, turned([(0.12, 1.5), (0.09, 1.95), (0.32, 2.1), (0.33, 2.17), (0, 2.12)], 10), gray(1.2), tint=SECOND, smooth=25.0)
    put(m, ball(0.13, None, None, 9, 7).at(0, 0, 2.28), GOLD, metal=1.0)
    for i in range(6):
        a = math.tau * i / 6
        c, s = math.cos(a), math.sin(a)
        put(m, tube([(c * 0.7, s * 0.7, 1.56), (c * 0.95, s * 0.95, 1.4), (c * 1.06, s * 1.06, 0.52)], [0.05, 0.045, 0.06], 6), "#a5dcf7", glow=0.35)
    m.export("places")
    m = Model("monument")
    for i, (r, z) in enumerate(((1.7, 0.0), (1.35, 0.25), (1.0, 0.5))):
        put(m, turned([(r, 0), (r, 0.22), (r - 0.06, 0.26), (0, 0.26)], 8).rot(0, 0, 22.5).at(0, 0, z), gray(1.0 + 0.08 * i), tint=SECOND, smooth=15.0)
    put(m, box(1.0, 1.0, 1.1, 0.06, top=0.9).at(0, 0, 1.3), gray(1.1), tint=SECOND)
    put(m, box(0.62, 0.05, 0.42, 0.02).at(0, -0.49, 1.3), GOLD, metal=1.0)
    stone = dict(tint=SECOND, smooth=40.0)
    for s in (-1, 1):
        put(m, tube([(0.17 * s, 0, 1.85), (0.19 * s, 0, 2.35), (0.15 * s, 0, 2.8)], [0.15, 0.14, 0.17], 8), gray(1.25), **stone)
        put(m, box(0.22, 0.38, 0.14, 0.04).at(0.17 * s, -0.06, 1.92), gray(1.2), **stone)
    put(m, box(0.62, 0.42, 0.7, 0.12, top=1.12, steps=2).at(0, 0, 3.05), gray(1.3), **stone)
    put(m, box(0.44, 0.42, 0.44, 0.13, steps=2).at(0, -0.02, 3.68), gray(1.35), **stone)
    put(m, turned([(0.27, 0), (0.28, 0.16), (0.16, 0.3), (0, 0.33)], 10).at(0, 0, 3.72), gray(1.15), **stone)
    put(m, tube([(0.38, 0, 3.3), (0.46, -0.16, 3.0), (0.16, -0.36, 2.9)], [0.13, 0.12, 0.1], 8), gray(1.25), **stone)
    put(m, tube([(-0.38, 0, 3.3), (-0.56, -0.05, 3.55), (-0.52, -0.08, 3.95)], [0.13, 0.12, 0.1], 8), gray(1.25), **stone)
    put(m, blade(1.25, 0.2, 0.06, 0.2).at(-0.52, -0.08, 4.05), GOLD, metal=1.0)
    put(m, box(0.46, 0.1, 0.08, 0.02).at(-0.52, -0.08, 4.08), GOLD, metal=1.0)
    put(m, tube([(0, 0.2, 3.35), (0, 0.42, 2.7), (0, 0.5, 1.9)], [(0.34, 0.05), (0.46, 0.05), (0.52, 0.05)], 10), gray(1.05), **stone)
    m.export("places")
    props()


def props():
    """One mesh each, in one file."""
    m = Model("props")
    m.use("lamp_post")
    put(m, turned([(0.18, 0), (0.17, 0.12), (0.08, 0.2), (0.06, 0.3)], 8), IRON, metal=0.6)
    put(m, tube([(0, 0, 0.25), (0, 0, 2.1)], [0.055, 0.04], 7), IRON, metal=0.6)
    put(m, box(0.26, 0.26, 0.32, 0.04, top=1.2).at(0, 0, 2.28), "#ffc766", glow=1.0, shade=0.0)
    put(m, cone(0.27, 0.2, 0.04, 4).rot(0, 0, 45).at(0, 0, 2.44), IRON, metal=0.6)
    for i in range(4):
        a = math.tau * (i + 0.5) / 4
        put(m, tube([(math.cos(a) * 0.17, math.sin(a) * 0.17, 2.1), (math.cos(a) * 0.21, math.sin(a) * 0.21, 2.46)], [0.02, 0.02], 4), IRON, metal=0.6)
    m.use("barrel")
    put(m, turned([(0.26, 0), (0.33, 0.25), (0.33, 0.45), (0.26, 0.7), (0.22, 0.7), (0.22, 0.66), (0, 0.66)], 10), PLANK)
    for z, r in ((0.13, 0.305), (0.57, 0.3)):
        put(m, ring(r, 0.022, 10, 4).at(0, 0, z), IRON, metal=1.0)
    m.use("crate")
    put(m, box(0.62, 0.62, 0.58, 0.02).at(0, 0, 0.3), LIGHT_WOOD)
    for sx in (-1, 1):
        for sy in (-1, 1):
            put(m, box(0.1, 0.1, 0.62, 0.012).at(sx * 0.28, sy * 0.28, 0.31), PLANK)
    for s in (-1, 1):
        put(m, box(0.08, 0.05, 0.66, 0.01).rot(0, 42).at(0, s * 0.315, 0.3), PLANK)
        put(m, box(0.66, 0.1, 0.08, 0.01).at(0, s * 0.28, 0.58), PLANK)
    m.use("sacks")
    for x, y, r, seed in ((0, 0, 0.27, 1), (0.36, 0.06, 0.23, 2), (0.15, -0.26, 0.2, 3)):
        put(m, ball(r, r * 0.9, r * 1.1, 9, 7).rough(0.02, seed).at(x, y, r * 0.95), "#b89a68")
        put(m, cone(r * 0.3, r * 0.5, r * 0.34, 7).at(x, y, r * 1.9), "#a98a58")
    m.use("fence")
    for x in (-0.7, 0.7):
        put(m, box(0.13, 0.13, 0.85, 0.03).at(x, 0, 0.42), PLANK)
    for z in (0.36, 0.66):
        put(m, box(1.5, 0.06, 0.12, 0.02).rot(0, 2).at(0, 0, z), LIGHT_WOOD)
    m.use("signpost")
    put(m, tube([(0, 0, 0), (0.02, 0, 1.7)], [0.07, 0.055], 7), BEAM)
    for z, s, t in ((1.45, 1, 8), (1.1, -1, -6)):
        put(m, plate([(-0.34, -0.11), (0.3, -0.11), (0.44, 0), (0.3, 0.11), (-0.34, 0.11)], 0.05, 0.01).size(s, 1, 1).rot(0, 0, t).at(0.14 * s, -0.07, z), LIGHT_WOOD)
    m.use("cart")
    put(m, box(1.3, 0.8, 0.08, 0.02).at(0, 0, 0.55), LIGHT_WOOD)
    for s in (-1, 1):
        put(m, box(1.3, 0.06, 0.3, 0.02).at(0, s * 0.4, 0.72), PLANK)
        put(m, ring(0.36, 0.045, 14, 5).rot(90).at(-0.15, s * 0.52, 0.38), BEAM)
        for i in range(3):
            put(m, box(0.68, 0.05, 0.05, 0.01).rot(0, 60 * i).at(-0.15, s * 0.52, 0.38), BEAM)
        put(m, tube([(0.6, s * 0.3, 0.55), (1.35, s * 0.26, 0.3)], [0.04, 0.03], 5), PLANK)
    for x, y, r, color in ((-0.3, 0.1, 0.22, "#d98a3a"), (0.05, -0.12, 0.2, "#c8742c"), (0.3, 0.12, 0.19, "#e09a48")):
        put(m, ball(r, r, r * 0.8, 9, 6).at(x, y, 0.72), color)
        put(m, tube([(x, y, 0.86), (x + 0.04, y, 0.98)], [0.03, 0.02], 5), "#5f7f3a")
    m.use("hay")
    put(m, box(0.95, 0.62, 0.52, 0.09, steps=2).at(0, 0, 0.27), "#dcb556")
    for x in (-0.25, 0.25):
        put(m, box(0.05, 0.65, 0.55, 0.02).at(x, 0, 0.27), "#a5793a")
    m.use("tent")
    for s in (-1, 1):
        put(m, box(0.06, 2.1, 1.75, 0.01).rot(0, -36 * s).at(0.52 * s, 0, 0.72), gray(1.0 if s > 0 else 0.86), tint=MAIN)
    for y in (-1.05, 1.05):
        put(m, tube([(0, y, 0), (0, y, 1.56)], [0.05, 0.04], 6), BEAM)
    put(m, tube([(0, -1.15, 1.47), (0, 1.15, 1.47)], [0.04, 0.04], 6), BEAM)
    put(m, box(1.0, 1.3, 0.1, 0.04).at(0, 0.2, 0.08), "#6b5a48")
    m.use("brazier")
    for i in range(3):
        a = math.tau * i / 3
        put(m, tube([(math.cos(a) * 0.3, math.sin(a) * 0.3, 0), (math.cos(a) * 0.12, math.sin(a) * 0.12, 0.7)], [0.03, 0.03], 5), IRON, metal=1.0)
    put(m, turned([(0.1, 0.55), (0.32, 0.8), (0.34, 0.86), (0.28, 0.86), (0, 0.72)], 9), IRON, metal=1.0)
    put(m, rock(0.24, 0.24, 0.1, 0.2, 4).at(0, 0, 0.84), "#ff8a2e", glow=1.0, shade=0.0)
    m.use("torch")
    put(m, tube([(0, 0.06, -0.3), (0, -0.08, 0.16)], [0.035, 0.05], 6), BEAM)
    put(m, turned([(0.05, 0), (0.09, 0.07), (0.08, 0.13), (0, 0.13)], 8).at(0, -0.09, 0.12), IRON, metal=1.0)
    put(m, rock(0.07, 0.07, 0.06, 0.1, 2).at(0, -0.09, 0.25), "#ff9a3c", glow=1.0, shade=0.0)
    m.use("palisade")
    for i in range(5):
        put(m, tube([(-0.6 + 0.3 * i, 0, 0), (-0.6 + 0.3 * i, 0.02, 1.25 + 0.08 * (i % 2)), (-0.6 + 0.3 * i, 0.02, 1.5 + 0.08 * (i % 2))], [0.15, 0.14, 0.015], 7), PLANK if i % 2 else "#7b5535")
    put(m, box(1.5, 0.08, 0.12, 0.02).at(0, -0.14, 0.9), BEAM)
    m.export("places")


# ---------------------------------------------------------------- shops and workplaces


def awning(m, wide=2.1, deep=1.15, z=1.95, front=-0.15):
    for sx in (-1, 1):
        for y, high in ((front - deep / 2, z - 0.22), (front + deep / 2, z + 0.12)):
            put(m, box(0.1, 0.1, high, 0.015).at(sx * (wide / 2 - 0.06), y, high / 2), BEAM)
    stripes = 7
    for i in range(stripes):
        w = (wide + 0.2) / stripes
        x = -(wide + 0.2) / 2 + w * (i + 0.5)
        color, tint = (gray(1), MAIN) if i % 2 == 0 else ("#f3ead8", KEEP)
        put(m, box(w, deep + 0.35, 0.05, 0.0).rot(17).at(x, front - 0.06, z), color, tint=tint, shade=0.1)
        put(m, plate([(-w / 2, 0), (w / 2, 0), (w / 2, -0.12), (0, -0.2), (-w / 2, -0.12)], 0.04, 0.0).at(x, front - deep / 2 - 0.22, z - 0.2), color, tint=tint, shade=0.1)


def counter(m, wide=2.0, deep=0.7, high=0.85, y=-0.2):
    put(m, box(wide, deep, 0.1, 0.025).at(0, y, high), LIGHT_WOOD)
    put(m, box(wide - 0.16, deep - 0.14, high - 0.08, 0.02).at(0, y, (high - 0.08) / 2), PLANK)
    for i in range(5):
        put(m, box(0.06, deep - 0.08, high - 0.1, 0.01).at(-(wide - 0.3) / 2 + (wide - 0.3) * i / 4, y, (high - 0.1) / 2), BEAM)


def bottle(m, x, y, z, color, size=1.0, glow=0.5):
    put(m, turned([(0.06, 0), (0.1, 0.05), (0.1, 0.12), (0.04, 0.2), (0.035, 0.27), (0, 0.27)], 8).size(size).at(x, y, z), color, glow=glow, shade=0.2)
    put(m, turned([(0.035, 0), (0.04, 0.05), (0, 0.055)], 7).size(size).at(x, y, z + 0.26 * size), "#c49a68")


def stations():
    m = Model("general")
    counter(m)
    awning(m)
    for x, color in ((-0.75, "#d8574a"), (-0.25, "#f1b548"), (0.25, "#7fae4b")):
        put(m, box(0.44, 0.5, 0.14, 0.02).at(x, -0.22, 0.96), PLANK)
        for i in range(6):
            put(m, ball(0.085, None, None, 7, 5).at(x - 0.12 + 0.12 * (i % 3), -0.32 + 0.2 * (i // 3), 1.06), color)
    bottle(m, 0.62, -0.25, 0.9, "#57b2e8")
    bottle(m, 0.8, -0.12, 0.9, "#e0585c")
    put(m, turned([(0.26, 0), (0.33, 0.25), (0.26, 0.6), (0, 0.6)], 10).at(1.25, 0.3, 0), PLANK)
    put(m, ball(0.26, 0.24, 0.3, 9, 7).at(-1.25, 0.2, 0.28), "#b89a68")
    m.export("places")

    m = Model("weapons")
    for s in (-1, 1):
        put(m, box(0.12, 0.5, 0.1, 0.02).at(s * 0.95, 0, 0.05), BEAM)
        put(m, box(0.12, 0.12, 1.55, 0.02).at(s * 0.95, 0, 0.8), BEAM)
    for z in (0.5, 1.3):
        put(m, box(2.0, 0.1, 0.1, 0.02).at(0, -0.04, z), PLANK)
    for i, x in enumerate((-0.65, -0.3)):
        put(m, blade(0.85, 0.13, 0.035, 0.22).rot(0, 180).at(x, -0.13, 1.2), STEEL, metal=1.0)
        put(m, box(0.3, 0.06, 0.06, 0.015).at(x, -0.13, 1.22), GOLD, metal=1.0)
        put(m, box(0.05, 0.05, 0.22, 0.01).at(x, -0.13, 1.36), "#6b4528")
    put(m, tube([(0.05, -0.13, 0.15), (0.05, -0.13, 1.75)], [0.03, 0.03], 6), PLANK)
    put(m, plate([(0, 0), (0.24, 0.1), (0.3, 0.26), (0.24, 0.42), (0, 0.32)], 0.05, 0.03, 0.9).at(0.06, -0.13, 1.25), STEEL, metal=1.0)
    put(m, turned([(0, 0.1), (0.16, 0.08), (0.34, 0.0), (0.34, -0.03), (0, 0.0)][::-1], 14).rot(90).at(0.58, -0.12, 0.92), gray(1), tint=MAIN)
    put(m, ring(0.33, 0.035, 14, 5).rot(90).at(0.58, -0.13, 0.92), STEEL, metal=1.0)
    put(m, ball(0.08, 0.07, 0.08, 8, 6).at(0.58, -0.22, 0.92), STEEL, metal=1.0)
    banner(m, 0.0, 0.1, 2.1, 1.5, 0.5)
    for s in (-1, 1):
        put(m, box(0.1, 0.1, 0.75, 0.015).at(s * 0.8, 0.12, 1.85), BEAM)
    m.export("places")

    m = Model("armor")
    for x, tint in ((-0.55, MAIN), (0.55, KEEP)):
        put(m, turned([(0.3, 0), (0.28, 0.07), (0.06, 0.1)], 9).at(x, 0, 0), BEAM)
        put(m, tube([(x, 0, 0), (x, 0, 1.5)], [0.05, 0.05], 6), PLANK)
        color = gray(1) if tint == MAIN else STEEL
        put(m, box(0.56, 0.38, 0.6, 0.12, top=1.12, steps=2).at(x, 0, 1.05), color, tint=tint, metal=0.8)
        put(m, box(0.5, 0.36, 0.2, 0.05).at(x, 0, 0.68), "#6b4528")
        for s in (-1, 1):
            put(m, ball(0.17, 0.19, 0.14, 10, 6).at(x + s * 0.35, 0, 1.3), color, tint=tint, metal=0.8)
        put(m, turned([(0.2, 0), (0.22, 0.18), (0.14, 0.32), (0, 0.36)], 10).at(x, 0, 1.5), color, tint=tint, metal=0.8)
        put(m, box(0.28, 0.05, 0.05, 0.01).at(x, -0.2, 1.62), DARK)
        put(m, box(0.05, 0.04, 0.5, 0.012).at(x, -0.2, 1.05), GOLD, metal=1.0)
    put(m, turned([(0.0, 0.06), (0.3, 0.0), (0.3, 0.03), (0, 0.1)], 12).rot(70).at(0, -0.45, 0.28), "#a8473c")
    m.export("places")

    m = Model("cook")
    for i in range(9):
        a = math.tau * i / 9
        put(m, rock(0.14, 0.12, 0.11, 0.14, i).at(math.cos(a) * 0.5, math.sin(a) * 0.5, 0.06), STONE)
    for i in range(4):
        put(m, tube([(0.36, 0, 0.05), (-0.1, 0, 0.2)], [0.06, 0.05], 6).rot(0, 0, 90 * i + 20), "#4b3222")
    put(m, rock(0.22, 0.22, 0.1, 0.2, 3).at(0, 0, 0.12), "#ff7a26", glow=1.0, shade=0.0)
    for i in range(3):
        a = math.tau * i / 3 + 0.5
        put(m, tube([(math.cos(a) * 0.72, math.sin(a) * 0.72, 0), (0, 0, 1.55)], [0.045, 0.035], 6), BEAM)
    put(m, tube([(0, 0, 1.5), (0, 0, 0.98)], [0.014, 0.014], 4), IRON, metal=1.0)
    put(m, turned([(0.1, 0), (0.27, 0.07), (0.33, 0.24), (0.29, 0.42), (0.34, 0.46), (0.28, 0.46), (0.25, 0.38), (0, 0.38)], 12).at(0, 0, 0.5), "#3c3f48", metal=0.8)
    put(m, turned([(0, 0.0), (0.26, 0), (0, 0.02)], 12).at(0, 0, 0.89), "#d98a3a", glow=0.2)
    put(m, box(0.85, 0.5, 0.08, 0.02).at(1.15, 0.1, 0.62), LIGHT_WOOD)
    for sx in (-1, 1):
        for sy in (-1, 1):
            put(m, box(0.08, 0.08, 0.6, 0.01).at(1.15 + sx * 0.34, 0.1 + sy * 0.18, 0.3), PLANK)
    put(m, ball(0.17, 0.11, 0.1, 9, 6).at(1.0, 0.1, 0.72), "#c8894a")
    put(m, box(0.1, 0.24, 0.02, 0.005).at(1.35, 0.1, 0.68), STEEL, metal=1.0)
    m.export("places")

    m = Model("smith")
    # An oven with a chimney, an anvil on a block, a bucket.
    courses(m, 0.5, 0.35, 1.25, 1.0, 1.15, 5)
    put(m, box(0.6, 0.12, 0.5, 0.05).at(0.5, -0.14, 0.62), DARK)
    put(m, box(0.5, 0.14, 0.3, 0.05).at(0.5, -0.15, 0.56), "#ff6a1e", glow=1.0, shade=0.0)
    put(m, cone(0.58, 0.55, 0.24, 4).rot(0, 0, 45).at(0.5, 0.4, 1.15), "#6f6b76", smooth=15.0)
    put(m, box(0.42, 0.42, 0.9, 0.03).at(0.5, 0.4, 2.0), STONE)
    put(m, turned([(0.26, 0), (0.24, 0.4), (0, 0.4)], 9).at(-0.65, -0.3, 0), PLANK)
    put(m, box(0.3, 0.24, 0.12, 0.03).at(-0.65, -0.3, 0.46), IRON, metal=1.0)
    put(m, box(0.17, 0.16, 0.12, 0.02).at(-0.65, -0.3, 0.56), IRON, metal=1.0)
    put(m, box(0.5, 0.26, 0.14, 0.03).at(-0.62, -0.3, 0.68), "#747a87", metal=1.0)
    put(m, cone(0.1, 0.3, 0.02, 8).rot(0, -90).at(-0.86, -0.3, 0.69), "#747a87", metal=1.0)
    put(m, box(0.28, 0.07, 0.03, 0.005).at(-0.58, -0.3, 0.77), "#ff8a3c", glow=1.0, shade=0.0)
    put(m, turned([(0.19, 0), (0.23, 0.34), (0.19, 0.34), (0.17, 0.26), (0, 0.26)], 10).at(-0.35, 0.4, 0), PLANK)
    put(m, turned([(0, 0), (0.18, 0), (0, 0.01)], 10).at(-0.35, 0.4, 0.28), "#49a0d8", metal=0.6)
    put(m, tube([(-1.0, 0.2, 0.05), (-0.95, 0.35, 0.95)], [0.03, 0.03], 5), LIGHT_WOOD)
    put(m, box(0.28, 0.14, 0.14, 0.02).at(-0.95, 0.36, 0.95), IRON, metal=1.0)
    m.export("places")

    m = Model("alchemist")
    counter(m, 1.9, 0.65, 0.8, -0.1)
    put(m, box(1.9, 0.1, 1.9, 0.02).at(0, 0.3, 0.95), PLANK)
    for z in (1.2, 1.62):
        put(m, box(1.8, 0.28, 0.06, 0.01).at(0, 0.2, z), LIGHT_WOOD)
        for i in range(6):
            bottle(m, -0.72 + 0.29 * i, 0.18, z + 0.03, ("#e0585c", "#57b2e8", "#8fd05a", "#c58ae8", "#f1b548", "#5ad0c0")[(i + int(z * 5)) % 6], 0.85)
    put(m, turned([(0.1, 0), (0.22, 0.08), (0.24, 0.2), (0.19, 0.3), (0.22, 0.33), (0.17, 0.33), (0, 0.28)], 11).at(-0.4, -0.15, 0.86), "#3c3f48", metal=0.8)
    put(m, turned([(0, 0), (0.18, 0), (0, 0.02)], 11).at(-0.4, -0.15, 1.15), gray(1.3), tint=MAIN, glow=0.9, shade=0.0)
    for x, y, r in ((-0.45, -0.18, 0.05), (-0.34, -0.1, 0.035), (-0.4, -0.15, 0.03)):
        put(m, ball(r, None, None, 7, 5).at(x, y, 1.19 + r), gray(1.6), tint=MAIN, glow=0.9, shade=0.0)
    bottle(m, 0.25, -0.2, 0.85, "#c58ae8", 1.5, 0.7)
    put(m, box(0.34, 0.26, 0.05, 0.01).rot(0, 0, 14).at(0.65, -0.15, 0.88), "#8e3b36")
    put(m, box(0.3, 0.23, 0.06, 0.005).rot(0, 0, 14).at(0.65, -0.15, 0.89), "#f3ead8")
    put(m, turned([(1.15, 0.0), (1.2, -0.06), (0.75, 0.2), (0.02, 0.5)][::-1], 4).rot(0, 0, 45).at(0, 0.12, 1.98), gray(1), tint=MAIN, smooth=15.0)
    m.export("places")

    m = Model("jeweler")
    counter(m, 1.9, 0.75, 0.75, -0.1)
    put(m, box(1.75, 0.6, 0.06, 0.02).at(0, -0.1, 0.83), "#5b2f5f")
    for i, color in enumerate(("#ff5a6e", "#58c6ff", "#7ee07a", "#ffd24a", "#c98aff")):
        x = -0.68 + 0.34 * i
        put(m, box(0.22, 0.22, 0.1, 0.02).at(x, -0.2, 0.9), "#f3ead8")
        put(m, turned([(0.0, 0), (0.085, 0.09), (0.06, 0.14), (0, 0.15)], 6).at(x, -0.2, 0.96), color, glow=0.55, metal=0.5, smooth=12.0)
    put(m, turned([(0.14, 0), (0.05, 0.06), (0.05, 0.2), (0.12, 0.34), (0.1, 0.42), (0, 0.44)], 10).at(-0.45, 0.12, 0.86), "#3b2b45")
    put(m, ring(0.115, 0.016, 12, 5).rot(64).at(-0.45, 0.06, 1.14), GOLD, metal=1.0)
    for i in range(3):
        put(m, ring(0.055, 0.014, 10, 5).rot(90).at(0.1 + 0.17 * i, 0.08, 0.93), GOLD, metal=1.0)
    put(m, box(0.3, 0.22, 0.16, 0.03).at(0.72, 0.1, 0.93), "#7c3f36")
    awning(m, 2.0, 1.1, 1.9, -0.1)
    m.export("places")

    m = Model("workbench")
    put(m, box(1.9, 0.75, 0.12, 0.02).at(0, 0, 0.8), LIGHT_WOOD)
    for sx in (-1, 1):
        for sy in (-1, 1):
            put(m, box(0.14, 0.14, 0.78, 0.02).at(sx * 0.8, sy * 0.26, 0.39), PLANK)
    put(m, box(1.6, 0.5, 0.07, 0.01).at(0, 0, 0.25), PLANK)
    put(m, box(1.9, 0.06, 0.75, 0.02).at(0, 0.38, 1.2), PLANK)
    put(m, plate([(0, 0), (0.6, 0.05), (0.6, 0.16), (0, 0.24)], 0.02).at(-0.75, 0.32, 1.1), STEEL, metal=1.0)
    put(m, box(0.16, 0.05, 0.2, 0.03).at(-0.8, 0.32, 1.2), BEAM)
    put(m, box(0.04, 0.04, 0.42, 0.01).at(0.15, 0.32, 1.2), BEAM)
    put(m, box(0.2, 0.08, 0.1, 0.015).at(0.15, 0.32, 1.42), IRON, metal=1.0)
    put(m, box(0.05, 0.03, 0.36, 0.008).at(0.5, 0.32, 1.25), STEEL, metal=1.0)
    put(m, box(1.0, 0.22, 0.05, 0.01).rot(0, 0, 12).at(-0.2, -0.05, 0.89), "#c99a62")
    put(m, box(0.3, 0.12, 0.13, 0.03).at(0.05, -0.08, 0.98), BEAM)
    put(m, box(0.06, 0.1, 0.16, 0.01).rot(-20).at(0.1, -0.08, 1.02), STEEL, metal=1.0)
    for i in range(3):
        put(m, tube([(-0.6, -0.1 + 0.15 * i, 0.34), (0.5, -0.1 + 0.15 * i, 0.34)], [0.07, 0.07], 7), "#9a7048")
    m.export("places")

    m = Model("ferry")
    for i in range(6):
        put(m, box(1.3, 0.3, 0.08, 0.015).at(-1.2, 0.95 - 0.33 * i, 0.3), LIGHT_WOOD if i % 2 else PLANK)
    for sx in (-1, 1):
        for y in (0.9, -0.75):
            put(m, tube([(-1.2 + sx * 0.6, y, -0.4), (-1.2 + sx * 0.6, y, 0.75)], [0.09, 0.08], 7), BEAM)
    # A boat with a small sail.
    hull = turned([(0.0, 0), (0.34, 0.05), (0.46, 0.28), (0.5, 0.45), (0.44, 0.45), (0.38, 0.2), (0, 0.12)], 14)
    put(m, hull.bend(lambda v: (v.x, v.y * (2.5 - 0.5 * abs(v.y)), v.z + 0.16 * v.y * v.y * 2.4)).at(0.25, -0.1, -0.05), PLANK)
    put(m, ring(0.48, 0.035, 16, 5).bend(lambda v: (v.x, v.y * (2.5 - 0.5 * abs(v.y)), v.z + 0.16 * v.y * v.y * 2.4)).at(0.25, -0.1, 0.4), BEAM)
    put(m, box(0.8, 0.2, 0.05, 0.01).at(0.25, 0.35, 0.3), LIGHT_WOOD)
    put(m, tube([(0.25, -0.2, 0.05), (0.25, -0.2, 2.1)], [0.05, 0.035], 6), BEAM)
    put(m, plate([(0.0, 0.0), (0.0, 1.35), (0.85, 0.1)], 0.03).rot(0, 0, 70).at(0.25, -0.18, 0.62).bend(lambda v: v), "#f3ead8", sway=0.02)
    put(m, plate([(0.0, 0.52), (0.0, 0.85), (0.38, 0.53), (0.6, 0.12), (0.6, 0.14)][:3], 0.04).rot(0, 0, 70).at(0.25, -0.18, 0.62), gray(1), tint=MAIN, sway=0.02)
    m.export("places")


# ---------------------------------------------------------------- in the cave


def cave():
    m = Model("chest")
    m.bone("root", None, (0, 0, 0)).bone("lid", "root", (0, 0.24, 0.36))
    b = dict(smooth=35.0)
    m.add(box(0.84, 0.54, 0.36, 0.03).at(0, 0, 0.2), PLANK, "root", **b)
    m.add(box(0.7, 0.42, 0.08, 0.01).at(0, 0, 0.345), GOLD, "root", metal=1.0, glow=0.5, **b)
    for x in (-0.3, 0.3):
        m.add(box(0.1, 0.58, 0.39, 0.02).at(x, 0, 0.2), gray(1), "root", tint=MAIN, metal=0.8, **b)
    m.add(box(0.88, 0.58, 0.06, 0.02).at(0, 0, 0.04), BEAM, "root", **b)
    top = turned([(0.0, 0), (0.28, 0), (0.28, 0.84), (0, 0.84)], 14).rot(0, 90).at(-0.42, 0, 0)
    top = top.bend(lambda v: (v.x, v.y * 0.97, max(v.z, 0.0) * 0.85))
    m.add(top.at(0, 0, 0.38), PLANK, "lid", **b)
    for x in (-0.3, 0.3):
        band = turned([(0.27, 0), (0.3, 0), (0.3, 0.1), (0.27, 0.1)], 14).rot(0, 90).at(x - 0.05, 0, 0).bend(lambda v: (v.x, v.y * 0.97, max(v.z, 0.0) * 0.86))
        m.add(band.at(0, 0, 0.38), gray(1), "lid", tint=MAIN, metal=0.8, **b)
    m.add(box(0.88, 0.58, 0.05, 0.015).at(0, 0, 0.39), BEAM, "lid", **b)
    m.add(box(0.16, 0.06, 0.19, 0.03).at(0, -0.3, 0.39), GOLD, "lid", metal=1.0, **b)
    m.add(box(0.03, 0.03, 0.07, 0.005).at(0, -0.33, 0.38), DARK, "lid", **b)
    shut = {"root": (0, 0, 0), "lid": (0, 0, 0)}
    m.clip("idle", [(0, shut), (30, shut)], True)
    m.clip("open", [(0, shut), (4, {"root": (0, 0, 0, 0, 0, 0, (1.06, 0.9, 1.06)), "lid": (4, 0, 0)}), (10, {"root": (0, 0, 0, 0, 0, 0, (0.96, 1.1, 0.96)), "lid": (-122, 0, 0)}), (14, {"root": (0, 0, 0), "lid": (-98, 0, 0)}), (18, {"root": (0, 0, 0), "lid": (-108, 0, 0)}), (24, {"root": (0, 0, 0), "lid": (-105, 0, 0)})])
    m.export("places")

    m = Model("rubble")
    for x, y, z, r, seed in ((0, 0.05, 0.38, 0.46, 2), (-0.34, -0.14, 0.22, 0.3, 5), (0.34, -0.1, 0.24, 0.33, 8), (0.02, -0.34, 0.14, 0.22, 11), (-0.2, 0.25, 0.5, 0.28, 14), (0.25, 0.22, 0.62, 0.24, 17)):
        put(m, rock(r, r * 0.9, r * 0.85, 0.15, seed, 1).at(x, y, z), gray(1.1 - 0.05 * (seed % 4)), tint=MAIN, smooth=18.0, shade=0.6)
    put(m, tube([(-0.5, -0.3, 0.1), (0.3, -0.42, 0.62)], [0.07, 0.06], 6), BEAM)
    m.export("places")

    m = Model("pillar")
    put(m, box(0.95, 0.95, 0.22, 0.05).at(0, 0, 0.11), gray(0.9), tint=MAIN)
    put(m, turned([(0.4, 0.2), (0.34, 0.32), (0.31, 1.0), (0.3, 1.9), (0.38, 2.05)], 10), gray(1), tint=MAIN, smooth=20.0)
    put(m, box(0.88, 0.88, 0.2, 0.05).at(0, 0, 2.15), gray(1.1), tint=MAIN)
    for z in (0.85, 1.4):
        put(m, ring(0.325, 0.035, 10, 5).at(0, 0, z), gray(1.2), tint=MAIN)
    for i in range(4):
        put(m, plate([(-0.05, -0.08), (0.05, -0.08), (0.05, 0.08), (-0.05, 0.08)], 0.03).at(0, -0.325, 1.12).rot(0, 0, 90 * i), gray(1.3), tint=SECOND, glow=1.0, shade=0.0)
    put(m, rock(0.2, 0.18, 0.1, 0.15, 3).at(0.5, -0.45, 0.05), gray(0.9), tint=MAIN, smooth=18.0)
    m.export("places")
    # Broken off half way.
    m = Model("pillar_broken")
    put(m, box(0.95, 0.95, 0.22, 0.05).at(0, 0, 0.11), gray(0.9), tint=MAIN)
    put(m, turned([(0.4, 0.2), (0.34, 0.32), (0.31, 0.95), (0, 0.9)], 10).bend(lambda v: (v.x, v.y, v.z + (0.3 * v.x + 0.12 * math.sin(v.y * 9) if v.z > 0.8 else 0))), gray(1), tint=MAIN, smooth=20.0)
    put(m, tube([(0.45, -0.5, 0.28), (1.15, -0.2, 0.28)], [0.3, 0.3], 10), gray(0.95), tint=MAIN, smooth=20.0)
    m.export("places")

    # Two towers of old stone with the way between them. 4 wide.
    m = Model("gate")
    for s in (-1, 1):
        courses(m, s * 1.75, 0, 0.9, 1.1, 2.7, 3 + s, tint=MAIN)
        put(m, box(1.1, 1.3, 0.22, 0.05).at(s * 1.75, 0, 2.78), gray(1.1), tint=MAIN)
        put(m, box(0.1, 0.1, 0.34, 0.02).at(s * 1.75, -0.6, 1.75), BEAM)
        put(m, rock(0.11, 0.11, 0.13, 0.1, 3).at(s * 1.75, -0.66, 2.0), "#ff9a3c", glow=1.0, shade=0.0)
    for i in range(9):
        a = math.radians(180 * i / 8)
        put(m, box(0.5, 0.95, 0.44, 0.04).rot(0, 90 - math.degrees(a)).at(math.cos(a) * 1.42, 0, 1.75 + math.sin(a) * 1.15), gray(0.95 if i % 2 else 1.1), tint=MAIN)
    put(m, turned([(0, 0), (0.3, 0), (0.3, 0.14), (0, 0.14)], 8).rot(90).at(0, -0.42, 3.02), gray(1.3), tint=SECOND, glow=0.9, shade=0.0)
    m.export("places")

    m = Model("star")
    put(m, turned([(0.7, 0), (0.66, 0.12), (0.4, 0.16), (0.34, 0.5), (0.5, 0.62), (0, 0.62)], 8), gray(0.9), tint=SECOND, smooth=15.0)
    put(m, turned([(0, 0), (0.26, 0.32), (0.2, 0.55), (0, 0.95)], 6).at(0, 0, 0.78), gray(1.3), tint=MAIN, glow=0.9, smooth=12.0, shade=0.2)
    for i in range(3):
        a = math.tau * i / 3
        put(m, turned([(0, 0), (0.07, 0.1), (0, 0.28)], 5).at(math.cos(a) * 0.44, math.sin(a) * 0.44, 1.0), gray(1.5), tint=MAIN, glow=1.0, smooth=12.0, shade=0.0)
    m.export("places")


ALL = {"houses": houses, "walls": walls, "town": town, "stations": stations, "cave": cave}
