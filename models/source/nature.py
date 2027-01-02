"""Trees, stones and plants. Every model holds a few versions, one mesh each: a, b and c.

Leaves and stone take the first color of the game, trunks and gems the second.
"""
import math
import random

from kit import KEEP, MAIN, SECOND, Model, ball, box, cone, gray, plate, ring, rock, tube, turned

BARK = gray(1)


def crown(m, x, y, z, r, seed, light=1.0, flat=0.82):
    """A heap of leaves: a rough ball with smaller ones around its lower half."""
    rng = random.Random(seed)
    m.add(rock(r, r, r * flat, 0.09, seed, 2).at(x, y, z), gray(light), None, tint=MAIN, smooth=38.0, shade=0.5, sway=0.02)
    for i in range(4):
        a = math.tau * (i + rng.random() * 0.6) / 4
        s = r * rng.uniform(0.42, 0.58)
        m.add(rock(s, s, s * flat, 0.1, seed + i + 1, 1).at(x + math.cos(a) * r * 0.74, y + math.sin(a) * r * 0.74, z + rng.uniform(-0.25, 0.25) * r), gray(light * rng.uniform(0.86, 1.1)), None, tint=MAIN, smooth=38.0, shade=0.5, sway=0.02)


def roots(m, r, count=5, out=2.1, seed=1):
    rng = random.Random(seed)
    for i in range(count):
        a = math.tau * (i + rng.random() * 0.5) / count
        c, s = math.cos(a), math.sin(a)
        m.add(tube([(c * r * 0.5, s * r * 0.5, r * 1.3), (c * r * 1.25, s * r * 1.25, r * 0.36), (c * r * out, s * r * out, -0.03)], [r * 0.5, r * 0.36, r * 0.1], 6), BARK, None, tint=SECOND)


def tree_round():
    m = Model("tree_round")
    m.use("a")
    m.add(tube([(0, 0, -0.05), (0.03, 0, 0.5), (-0.02, 0.02, 1.1), (0.04, 0, 1.9)], [0.25, 0.18, 0.15, 0.1], 9), BARK, None, tint=SECOND)
    roots(m, 0.22)
    m.add(tube([(0, 0, 1.0), (0.3, -0.05, 1.4), (0.55, -0.1, 1.7)], [0.09, 0.07, 0.04], 6), BARK, None, tint=SECOND)
    m.add(tube([(0, 0, 1.15), (-0.28, 0.08, 1.5), (-0.5, 0.1, 1.9)], [0.08, 0.06, 0.04], 6), BARK, None, tint=SECOND)
    crown(m, 0.05, 0, 2.45, 0.82, 3)
    crown(m, 0.68, -0.18, 1.95, 0.52, 11, 0.92)
    crown(m, -0.64, 0.12, 2.1, 0.55, 23, 1.06)
    m.use("b")
    m.add(tube([(0, 0, -0.05), (-0.05, 0, 0.6), (0.04, 0.03, 1.4), (0.0, 0, 2.3)], [0.22, 0.16, 0.13, 0.08], 9), BARK, None, tint=SECOND)
    roots(m, 0.19, 4, 2.3, 4)
    m.add(tube([(0.02, 0, 1.2), (0.26, 0.06, 1.55), (0.36, 0.1, 1.9)], [0.07, 0.05, 0.03], 6), BARK, None, tint=SECOND)
    crown(m, 0.0, 0.0, 2.2, 0.72, 31, 0.94)
    crown(m, 0.08, 0.02, 2.95, 0.58, 37, 1.08)
    crown(m, 0.38, 0.1, 1.9, 0.42, 41, 0.9)
    m.use("c")
    m.add(tube([(0, 0, -0.05), (0.1, 0, 0.45), (0.05, 0.02, 0.95), (0.16, 0, 1.5)], [0.3, 0.23, 0.19, 0.12], 9), BARK, None, tint=SECOND)
    roots(m, 0.27, 6, 2.0, 7)
    for x, y, z in ((0.7, 0.1, 1.55), (-0.6, -0.1, 1.5), (0.1, 0.5, 1.7)):
        m.add(tube([(0.08, 0, 0.9), (x * 0.5, y * 0.5, z * 0.8), (x, y, z)], [0.11, 0.08, 0.05], 6), BARK, None, tint=SECOND)
    crown(m, 0.75, 0.05, 1.9, 0.56, 51, 0.95, 0.72)
    crown(m, -0.68, -0.1, 1.85, 0.6, 57, 0.9, 0.72)
    crown(m, 0.08, 0.1, 2.3, 0.78, 61, 1.06, 0.72)
    m.add(ball(0.07, 0.04, 0.1, 7, 5).at(0.06, -0.235, 0.62), gray(0.35), None, tint=SECOND)
    m.export("nature")


def skirt(m, z, r, high, points, seed, light):
    """One layer of a pine: a cone whose edge hangs in points."""
    rng = random.Random(seed)
    turn = rng.random() * math.tau
    verts = [(0.0, 0.0, z + high)]
    for ring_at, (far, low) in enumerate(((0.42, 0.62), (0.78, 0.22))):
        for i in range(points * 2):
            a = turn + math.tau * i / (points * 2)
            k = far * r * (1.06 if i % 2 else 0.96)
            verts.append((math.cos(a) * k, math.sin(a) * k, z + high * low))
    for i in range(points * 2):
        a = turn + math.tau * i / (points * 2)
        tip = i % 2 == 0
        k = r * (rng.uniform(0.98, 1.14) if tip else 0.84)
        verts.append((math.cos(a) * k, math.sin(a) * k, z + (-0.1 * r if tip else 0.06 * r)))
    verts.append((0.0, 0.0, z + high * 0.2))
    n = points * 2
    faces = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    for k in range(2):
        for i in range(n):
            a, b = 1 + k * n + i, 1 + k * n + (i + 1) % n
            faces.append((a, a + n, b + n, b))
    last = len(verts) - 1
    faces += [(1 + 2 * n + (i + 1) % n, 1 + 2 * n + i, last) for i in range(n)]
    from kit import Shape
    from mathutils import Vector
    m.add(Shape([Vector(v) for v in verts], faces), gray(light), None, tint=MAIN, smooth=32.0, shade=0.55, sway=0.018)


def tree_pine():
    m = Model("tree_pine")
    for name, layers, trunk, seed in (("a", ((0.75, 0.98, 1.05), (1.3, 0.8, 0.95), (1.85, 0.6, 0.85), (2.35, 0.4, 0.8)), 0.17, 3), ("b", ((0.6, 0.78, 0.95), (1.1, 0.68, 0.9), (1.6, 0.57, 0.85), (2.1, 0.45, 0.8), (2.6, 0.31, 0.8)), 0.15, 9), ("c", ((0.7, 1.1, 0.9), (1.2, 0.84, 0.85), (1.7, 0.56, 0.95)), 0.19, 15)):
        m.use(name)
        m.add(tube([(0, 0, -0.05), (0.02, 0, 0.5), (0, 0, 1.3)], [trunk * 1.15, trunk * 0.85, trunk * 0.6], 8), BARK, None, tint=SECOND)
        roots(m, trunk, 4, 2.0, seed)
        for i, (z, r, high) in enumerate(layers):
            skirt(m, z, r, high, 7 if i < 2 else 6, seed + i, 0.84 + 0.09 * i)
    m.export("nature")


def tree_palm():
    m = Model("tree_palm")
    for name, lean, high, leaves, seed in (("a", 0.5, 2.5, 9, 3), ("b", -0.35, 2.1, 8, 8), ("c", 0.75, 2.9, 9, 13)):
        m.use(name)
        rng = random.Random(seed)
        points, sizes = [], []
        for i in range(8):
            t = i / 7
            points.append((lean * t * t, 0.04 * math.sin(t * 5), high * t - 0.04))
            sizes.append(0.19 - 0.09 * t + (0.018 if i % 2 else 0.0))
        m.add(tube(points, sizes, 8), BARK, None, tint=SECOND)
        for i in range(1, 7):
            m.add(ring(sizes[i] * 1.02, 0.02, 8, 4).at(*points[i]), gray(0.72), None, tint=SECOND)
        top = points[-1]
        for i in range(leaves):
            a = 360 * i / leaves + rng.uniform(-10, 10)
            far = rng.uniform(1.0, 1.25)
            outline = [(-0.02, 0), (-0.15, 0.25), (-0.12, 0.42), (-0.17, 0.5), (-0.11, 0.66), (-0.14, 0.74), (-0.05, 0.9), (0, 1.05), (0.05, 0.9), (0.14, 0.74), (0.11, 0.66), (0.17, 0.5), (0.12, 0.42), (0.15, 0.25), (0.02, 0)]
            # Each half in an own shade, hanging down at the end.
            droop = rng.uniform(0.5, 0.8)
            for side in (-1, 1):
                half = [(0.0, 0.0)] + [(x, z) for x, z in outline if x * side > 0] if side < 0 else [(x, z) for x, z in outline if x > 0 or (x == 0 and z > 0)] + [(0.0, 0.0)]
                if side < 0:
                    half.append((0.0, 1.05))
                leaf = plate(half, 0.02, 0.0)
                leaf = leaf.bend(lambda v: (v.x * 1.1, -v.z * far, 0.34 * v.z - droop * v.z * v.z - abs(v.x) * 0.55 + v.y))
                m.add(leaf.rot(0, 0, a).at(top[0], top[1], top[2]), gray((1.05 if side > 0 else 0.84) * rng.uniform(0.9, 1.08)), None, tint=MAIN, sway=0.03, shade=0.3)
        for i in range(3):
            a = math.tau * i / 3 + 0.4
            m.add(ball(0.09, None, None, 8, 6).at(top[0] + math.cos(a) * 0.13, top[1] + math.sin(a) * 0.13, top[2] - 0.1), "#6a4426", None)
    m.export("nature")


def shard(m, x, y, high, r, pitch, roll, light, tint, glow, sides=6, z=-0.08):
    """A crystal with a cut tip."""
    body = turned([(r * 0.72, 0), (r, high * 0.3), (r * 0.9, high * 0.72), (0, high)], sides)
    m.add(body.rot(pitch, roll, (x * 91 + y * 47) * 9).at(x, y, z), gray(light), None, tint=tint, glow=glow, smooth=12.0, shade=0.6)


def tree_crystal():
    m = Model("tree_crystal")
    m.use("a")
    m.add(tube([(0, 0, -0.05), (0.06, 0, 0.5), (-0.03, 0, 1.1), (0.04, 0, 1.6)], [0.24, 0.17, 0.14, 0.09], 7), BARK, None, tint=SECOND, smooth=20.0)
    roots(m, 0.21, 5, 2.2, 2)
    for x, y, z in ((0.5, 0.0, 1.75), (-0.5, 0.06, 1.65), (0.05, 0.4, 1.9)):
        m.add(tube([(0, 0, 0.95), (x * 0.55, y * 0.55, z * 0.78), (x, y, z)], [0.1, 0.07, 0.04], 6), BARK, None, tint=SECOND, smooth=20.0)
    for x, y, z, high, r, roll in ((0.02, 0, 1.5, 1.5, 0.3, 2), (0.45, -0.04, 1.55, 1.05, 0.22, 26), (-0.45, 0.02, 1.45, 1.1, 0.23, -28), (0.22, -0.18, 1.4, 0.8, 0.17, 14), (-0.18, -0.2, 1.45, 0.75, 0.16, -16), (0.1, 0.34, 1.6, 0.95, 0.19, 6), (0.75, 0.05, 1.5, 0.6, 0.13, 48), (-0.72, 0.05, 1.42, 0.62, 0.13, -50)):
        shard(m, x, y, high, r, -6, roll, 1.0 if r > 0.2 else 1.2, MAIN, 0.3, 6, z)
    m.use("b")
    for x, y, high, r, pitch, roll in ((0, 0, 2.7, 0.34, 0, 4), (0.36, -0.06, 1.9, 0.25, -4, 16), (-0.36, 0.05, 2.1, 0.26, 3, -14), (0.1, -0.36, 1.2, 0.19, 18, 6), (-0.28, -0.3, 0.85, 0.15, 24, -20), (0.55, 0.2, 1.1, 0.17, -14, 30), (-0.58, 0.16, 0.95, 0.16, -10, -34)):
        shard(m, x, y, high, r, pitch, roll, 1.0 if high > 1.5 else 1.22, MAIN, 0.3)
    m.add(rock(0.5, 0.46, 0.2, 0.16, 5).at(0, 0, 0.04), BARK, None, tint=SECOND, smooth=20.0)
    m.export("nature")


def rocks():
    m = Model("rock")
    for name, parts in (("a", ((0, 0, 0.3, 0.56, 0.48, 0.46, 3), (0.42, -0.2, 0.15, 0.27, 0.24, 0.22, 8), (-0.44, -0.16, 0.12, 0.22, 0.2, 0.18, 12))), ("b", ((-0.1, 0, 0.4, 0.44, 0.4, 0.6, 21), (0.34, 0.05, 0.25, 0.34, 0.32, 0.38, 25), (0.12, -0.38, 0.1, 0.22, 0.17, 0.16, 29))), ("c", ((0, 0.05, 0.22, 0.62, 0.5, 0.32, 33), (-0.12, 0.02, 0.48, 0.38, 0.33, 0.25, 37), (0.48, -0.25, 0.09, 0.18, 0.16, 0.14, 41)))):
        m.use(name)
        for i, (x, y, z, a, b, c, seed) in enumerate(parts):
            m.add(rock(a, b, c, 0.15, seed, 1).at(x, y, z), gray(1.0 if i == 0 else 0.86), None, tint=MAIN, smooth=18.0, shade=0.6)
        m.add(ball(0.2, 0.16, 0.05, 8, 5).rough(0.02, 2).at(parts[0][0] + 0.12, parts[0][1] + 0.1, parts[0][2] + parts[0][5] * 0.84), "#6f9440", None, smooth=30.0)
    m.export("nature")


def ore():
    m = Model("ore")
    for name, seed, turn in (("a", 4, 0), ("b", 14, 50), ("c", 27, 110)):
        m.use(name)
        m.add(rock(0.56, 0.5, 0.48, 0.15, seed, 1).at(0, 0, 0.3), "#5d5b66", None, smooth=18.0, shade=0.6)
        m.add(rock(0.3, 0.26, 0.24, 0.15, seed + 2, 1).at(0.42, -0.14, 0.14), "#514f5a", None, smooth=18.0, shade=0.6)
        rng = random.Random(seed)
        # Nuggets that stick out, most of them to the front.
        for i in range(8):
            a = math.radians(turn + 200 + 20 * i * 1.15 + rng.uniform(-8, 8))
            up = rng.uniform(0.1, 1.15)
            c = math.cos(up)
            m.add(rock(rng.uniform(0.07, 0.13), rng.uniform(0.07, 0.11), rng.uniform(0.07, 0.12), 0.12, seed + i * 3, 0).at(math.cos(a) * 0.5 * c, math.sin(a) * 0.45 * c, 0.3 + math.sin(up) * 0.44), gray(1.15), None, tint=MAIN, metal=1.0, glow=0.12, smooth=12.0)
    m.export("nature")


def crystal():
    m = Model("crystal")
    for name, parts in (("a", ((0, 0, 1.25, 0.2, 0, 3), (0.24, -0.05, 0.85, 0.15, 4, 22), (-0.24, 0.0, 0.95, 0.16, -4, -20), (0.06, -0.26, 0.6, 0.12, 24, 6), (-0.16, -0.24, 0.45, 0.1, 30, -18), (0.38, 0.1, 0.5, 0.1, -6, 42))), ("b", ((-0.08, 0, 1.05, 0.19, 0, -8), (0.17, 0.02, 1.15, 0.17, -4, 12), (-0.34, -0.06, 0.6, 0.12, 8, -36), (0.36, -0.12, 0.65, 0.12, 14, 34), (0.02, -0.28, 0.5, 0.11, 32, 0)))):
        m.use(name)
        m.add(rock(0.5, 0.42, 0.16, 0.16, 7).at(0, 0, 0.05), "#4a4756", None, smooth=18.0)
        for x, y, high, r, pitch, roll in parts:
            shard(m, x, y, high, r, pitch, roll, 1.0 if high > 0.8 else 1.25, MAIN, 0.35)
    m.export("nature")


def leaf(wide, long, curl=0.5, lift=0.6):
    shape = plate([(-0.12 * wide, 0), (-wide * 0.5, long * 0.35), (-wide * 0.42, long * 0.65), (0, long), (wide * 0.42, long * 0.65), (wide * 0.5, long * 0.35), (0.12 * wide, 0)], 0.016, 0.0)
    return shape.bend(lambda v: (v.x, -v.z * (1 - 0.25 * curl), lift * v.z - curl * v.z * v.z / long - abs(v.x) * 0.3 + v.y))


def plants():
    m = Model("plant")
    for name, count, seed in (("a", 9, 3), ("b", 7, 8)):
        m.use(name)
        rng = random.Random(seed)
        for i in range(count):
            m.add(leaf(0.17, rng.uniform(0.4, 0.55), 0.7, rng.uniform(0.6, 1.3)).rot(0, 0, 360 * i / count + rng.uniform(-12, 12)).at(0, 0, 0.02), gray(rng.uniform(0.34, 0.5)), None, tint=MAIN, sway=0.12)
            m.add(leaf(0.15, rng.uniform(0.34, 0.5), 0.8, rng.uniform(0.4, 0.9)).rot(0, 0, 360 * i / count + 20).at(0, 0, 0.01), "#4f8f3c", None, sway=0.12)
        for i in range(4):
            a = math.tau * i / 4 + seed
            far, high = 0.13 if i else 0.0, 0.5 + 0.1 * (i % 2) + (0.12 if i == 0 else 0)
            x, y = math.cos(a) * far, math.sin(a) * far
            m.add(tube([(0, 0, 0), (x * 0.6, y * 0.6, high * 0.6), (x, y, high)], [0.016, 0.014, 0.012], 5), "#5f9a45", None, sway=0.12)
            for k in range(5):
                b = 72 * k + i * 20
                m.add(plate([(-0.02, 0), (-0.05, 0.08), (0, 0.14), (0.05, 0.08), (0.02, 0)], 0.014, 0.0).rot(-58).rot(0, 0, b).at(x, y, high), gray(1.25), None, tint=MAIN, glow=0.15, sway=0.12)
            m.add(ball(0.034, None, None, 7, 5).at(x, y, high + 0.02), "#ffe28a", None, glow=0.3, sway=0.12)
    m.export("nature")


def bush():
    m = Model("bush")
    for name, seed in (("a", 5), ("b", 17)):
        m.use(name)
        rng = random.Random(seed)
        for i, (x, y, r) in enumerate(((0, 0.02, 0.4), (0.3, -0.06, 0.29), (-0.3, -0.04, 0.3), (0.04, -0.22, 0.27))):
            m.add(rock(r, r, r * 0.86, 0.1, seed + i, 1).at(x, y, r * 0.72), ["#4f8a3a", "#5b9a42", "#467d36", "#63a548"][i], None, smooth=34.0, shade=0.6, sway=0.05)
        for i in range(16):
            a = math.tau * rng.random()
            up = rng.uniform(0.15, 1.2)
            x, y, z = math.cos(a) * 0.5 * math.cos(up), math.sin(a) * 0.42 * math.cos(up), 0.26 + 0.42 * math.sin(up)
            m.add(ball(0.056, None, None, 7, 5).at(x, y, z), gray(1.15), None, tint=MAIN, glow=0.12, sway=0.05)
    m.export("nature")


# ---------------------------------------------------------------- on the ground


def small():
    """Little things that cover the land. The game places thousands of these."""
    m = Model("small")
    rng = random.Random(3)
    m.use("tuft")
    for i in range(9):
        a = 360 * i / 9 + rng.uniform(-16, 16)
        high, wide, out = rng.uniform(0.22, 0.4), rng.uniform(0.03, 0.045), rng.uniform(0.08, 0.2)
        from kit import Shape
        from mathutils import Vector
        blade = Shape([Vector(v) for v in ((-wide, 0, 0), (wide, 0, 0), (wide * 0.7, -out * 0.4, high * 0.6), (-wide * 0.7, -out * 0.4, high * 0.6), (0, -out, high))], [(0, 1, 2, 3), (3, 2, 4), (3, 2, 1, 0), (4, 2, 3)])
        m.add(blade.at(0, -rng.uniform(0.0, 0.07), 0).rot(0, 0, a), gray(rng.uniform(0.9, 1.2)), None, tint=MAIN, smooth=80.0, shade=0.9, sway=0.5)
    m.use("flower")
    for x, y, high, turn in ((0, 0, 0.32, 0), (0.13, 0.06, 0.22, 30), (-0.1, 0.1, 0.25, 50)):
        m.add(tube([(x, y, 0), (x + 0.01, y, high)], [0.012, 0.01], 4), "#5f9a45", None, sway=0.4)
        for k in range(5):
            m.add(plate([(-0.02, 0), (-0.045, 0.06), (0, 0.1), (0.045, 0.06), (0.02, 0)], 0.012, 0.0).rot(-66).rot(0, 0, 72 * k + turn).at(x, y, high), gray(1.1), None, tint=MAIN, sway=0.4)
        m.add(ball(0.028, None, None, 6, 4).at(x, y, high + 0.015), "#ffd75e", None, sway=0.4)
    m.use("pebbles")
    for x, y, r, seed in ((0, 0, 0.12, 2), (0.19, 0.05, 0.075, 5), (-0.12, 0.13, 0.06, 7), (0.05, -0.16, 0.05, 9)):
        m.add(rock(r, r * 0.86, r * 0.62, 0.14, seed, 0).at(x, y, r * 0.3), gray(rng.uniform(0.85, 1.1)), None, tint=MAIN, smooth=20.0, shade=0.5)
    m.use("fern")
    for i in range(7):
        m.add(leaf(0.16, rng.uniform(0.4, 0.55), 0.9, 0.95).rot(0, 0, 360 * i / 7 + rng.uniform(-10, 10)), gray(rng.uniform(0.8, 1.05)), None, tint=MAIN, sway=0.25)
    m.use("mushroom")
    for x, y, high, r in ((0, 0, 0.22, 0.13), (0.15, 0.07, 0.13, 0.08), (-0.1, 0.11, 0.1, 0.07)):
        m.add(tube([(x, y, 0), (x, y, high)], [r * 0.34, r * 0.26], 7), "#efe2c6", None)
        m.add(turned([(r * 0.3, 0.0), (r, 0.0), (r * 0.94, r * 0.4), (r * 0.5, r * 0.8), (0, r * 0.88)], 10).at(x, y, high - 0.01), gray(1), None, tint=SECOND, glow=0.1)
        for k in range(3):
            a = k * 2.1 + x * 9
            m.add(ball(r * 0.14, r * 0.14, r * 0.07, 6, 4).at(x + math.cos(a) * r * 0.55, y + math.sin(a) * r * 0.55, high + r * 0.72), "#fff5dd", None)
    m.use("reeds")
    for i in range(7):
        x, y, high = rng.uniform(-0.18, 0.18), rng.uniform(-0.14, 0.14), rng.uniform(0.5, 0.85)
        m.add(tube([(x, y, -0.1), (x * 1.2, y, high * 0.6), (x * 1.5, y, high)], [0.016, 0.014, 0.006], 4), gray(rng.uniform(0.85, 1.1)), None, tint=MAIN, sway=0.25)
        if i % 2 == 0:
            m.add(ball(0.03, 0.03, 0.085, 6, 5).at(x * 1.45, y, high * 0.95), "#6e4a2c", None, sway=0.25)
    m.use("log")
    m.add(tube([(-0.5, 0, 0.15), (0, 0.02, 0.16), (0.5, -0.02, 0.15)], [0.15, 0.16, 0.15], 9), gray(0.9), None, tint=SECOND)
    for x in (-0.505, 0.505):
        m.add(turned([(0, 0), (0.12, 0.0), (0.12, 0.012), (0, 0.014)], 9).rot(0, 90).at(x, 0, 0.15), "#d9b98a", None)
    m.add(tube([(0.15, 0, 0.26), (0.2, 0.06, 0.42)], [0.05, 0.035], 6), gray(0.9), None, tint=SECOND)
    m.add(ball(0.24, 0.12, 0.05, 8, 5).at(-0.16, 0.02, 0.29), "#6f9440", None)
    m.use("stump")
    m.add(turned([(0.3, 0), (0.22, 0.1), (0.2, 0.3), (0.21, 0.32), (0, 0.325)], 10), gray(0.9), None, tint=SECOND)
    m.add(turned([(0.16, 0), (0.15, 0.012), (0, 0.014)], 10).at(0, 0, 0.322), "#d9b98a", None)
    for i in range(5):
        a = math.tau * i / 5
        m.add(tube([(math.cos(a) * 0.18, math.sin(a) * 0.18, 0.12), (math.cos(a) * 0.42, math.sin(a) * 0.42, -0.02)], [0.08, 0.03], 5), gray(0.85), None, tint=SECOND)
    m.use("bones")
    m.add(ball(0.13, 0.15, 0.12, 9, 7).at(-0.05, 0, 0.1), "#e3d9bd", None)
    m.add(box(0.13, 0.1, 0.07, 0.02).at(-0.05, -0.14, 0.05), "#e3d9bd", None)
    for s in (-1, 1):
        m.add(ball(0.03, 0.03, 0.035, 6, 5).at(-0.05 + s * 0.05, -0.125, 0.115), "#1b1720", None, shade=0.0)
    for i in range(4):
        m.add(ring(0.16 - 0.015 * i, 0.018, 9, 4, 180).rot(90, 0, 0).at(0.3, 0.1 + i * 0.1, 0.0), "#d6cbad", None)
    m.add(tube([(0.1, -0.24, 0.03), (0.4, -0.16, 0.03)], [0.024, 0.024], 5), "#e3d9bd", None)
    m.use("lily")
    for x, y, r, turn in ((0, 0, 0.2, 0), (0.3, 0.12, 0.14, 120), (-0.16, 0.26, 0.12, 220)):
        pad = [(0.0, 0.0)] + [(math.cos(math.radians(20 + 320 * k / 9)) * r, math.sin(math.radians(20 + 320 * k / 9)) * r) for k in range(10)]
        m.add(plate(pad, 0.02, 0.0).rot(-90).rot(0, 0, turn).at(x, y, 0.012), gray(1), None, tint=MAIN)
    for k in range(6):
        m.add(plate([(-0.02, 0), (-0.04, 0.07), (0, 0.13), (0.04, 0.07), (0.02, 0)], 0.012, 0.0).rot(-35).rot(0, 0, 60 * k).at(0.02, 0.02, 0.03), gray(1.3), None, tint=SECOND)
    m.use("cactus")
    m.add(tube([(0, 0, -0.03), (0, 0, 0.5), (0, 0, 0.95)], [0.13, 0.15, 0.09], 8), "#5f9454", None, smooth=30.0)
    m.add(tube([(0.1, 0, 0.42), (0.3, 0, 0.45), (0.32, 0, 0.72)], [0.065, 0.075, 0.05], 7), "#6aa05c", None)
    m.add(tube([(-0.1, 0, 0.3), (-0.26, 0, 0.34), (-0.27, 0, 0.55)], [0.055, 0.065, 0.045], 7), "#578a4c", None)
    m.add(ball(0.06, None, None, 7, 5).at(0, 0, 0.99), gray(1.1), None, tint=SECOND)
    m.use("spike")
    for x, y, high, r, roll in ((0, 0, 0.75, 0.17, 3), (0.2, 0.04, 0.45, 0.11, 12), (-0.18, -0.03, 0.36, 0.1, -12)):
        m.add(cone(r, high, 0.0, 7, 0.0).rough(0.014, 3).rot(0, roll).at(x, y, -0.02), gray(1), None, tint=MAIN, smooth=20.0, shade=0.6)
    m.export("nature")


ALL = {"tree_round": tree_round, "tree_pine": tree_pine, "tree_palm": tree_palm, "tree_crystal": tree_crystal, "rock": rocks, "ore": ore, "crystal": crystal, "plant_": plants, "bush": bush, "small": small}
