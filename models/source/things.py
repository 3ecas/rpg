"""Weapons, armor, food and materials.

What is held has its grip at the origin and points up, with the edge to the front.
Everything else stands on the ground. The first color of the game is the material.
"""
import math

from kit import KEEP, MAIN, SECOND, Model, Shape, ball, blade, box, cone, gray, plate, ring, rock, tube, turned

WOOD = "#7a5230"
DARK_WOOD = "#553722"
LEATHER = "#6b4528"
STEEL = "#b9c0cc"
IRON = "#565b67"
GOLD = "#e2ae45"
BONE = "#e6dcc0"
GLASS = "#dff1f7"
METAL = dict(tint=MAIN, metal=1.0)


class Thing(Model):
    def put(self, shape, color=None, **more):
        more.setdefault("smooth", 32.0)
        more.setdefault("shade", 0.16)
        return self.add(shape, gray(1) if color is None else color, None, **more)

    def done(self):
        self.export("items")


def grip(t, low, high, wrap=LEATHER, r=0.026):
    t.put(tube([(0, 0, low), (0, 0, high)], [r, r], 7), wrap)
    for i in range(4):
        t.put(ring(r * 1.05, 0.007, 7, 4).at(0, 0, low + (high - low) * (i + 0.5) / 4), "#8a6138")


def sword():
    t = Thing("sword")
    grip(t, -0.13, 0.08)
    t.put(ball(0.042, None, None, 8, 6).at(0, 0, -0.16), GOLD, metal=1.0)
    t.put(box(0.05, 0.3, 0.05, 0.015).at(0, 0, 0.1), GOLD, metal=1.0)
    for s in (-1, 1):
        t.put(ball(0.035, None, None, 7, 5).at(0, s * 0.15, 0.11), GOLD, metal=1.0)
    t.put(blade(0.78, 0.125, 0.036, 0.2, 0.92).at(0, 0, 0.12), **METAL)
    t.put(box(0.046, 0.028, 0.5, 0.01, top=0.5).at(0, 0, 0.38), gray(0.68), **METAL)
    t.put(ball(0.03, 0.03, 0.03, 8, 6).at(0.02, 0, 0.1), tint=SECOND, glow=0.8)
    t.done()


def dagger():
    t = Thing("dagger")
    grip(t, -0.1, 0.06, DARK_WOOD, 0.024)
    t.put(cone(0.035, 0.07, 0.01, 6).rot(180).at(0, 0, -0.09), GOLD, metal=1.0)
    t.put(tube([(0, -0.13, 0.13), (0, -0.07, 0.08), (0, 0.07, 0.08), (0, 0.13, 0.13)], [0.016, 0.026, 0.026, 0.016], 6), GOLD, metal=1.0)
    t.put(blade(0.42, 0.11, 0.03, 0.4, 0.75, -0.05).at(0, 0, 0.09), **METAL)
    t.done()


def greatsword():
    t = Thing("greatsword")
    grip(t, -0.28, 0.12, LEATHER, 0.032)
    t.put(turned([(0, 0), (0.06, 0.03), (0.05, 0.08), (0, 0.1)], 8).at(0, 0, -0.36), GOLD, metal=1.0)
    t.put(tube([(0, -0.24, 0.24), (0, -0.16, 0.14), (0, 0.16, 0.14), (0, 0.24, 0.24)], [0.02, 0.042, 0.042, 0.02], 7), GOLD, metal=1.0)
    t.put(blade(1.2, 0.2, 0.05, 0.14, 1.0).at(0, 0, 0.15), **METAL)
    t.put(box(0.064, 0.05, 0.8, 0.014, top=0.6).at(0, 0, 0.56), gray(0.62), **METAL)
    for z in (0.3, 0.48, 0.66):
        t.put(box(0.07, 0.03, 0.06, 0.008).at(0, 0, z), tint=SECOND, glow=0.8)
    t.done()


def haft(t, low, high, r=0.028, color=WOOD):
    t.put(tube([(0, 0, low), (0, 0.008, (low + high) / 2), (0, 0, high)], [r * 1.1, r, r * 1.05], 7), color)
    t.put(tube([(0, 0, -0.1), (0, 0, 0.09)], [r * 1.25, r * 1.25], 7), LEATHER)


def axe_head(t, z, size, both=False, **more):
    for turn in (0, 180) if both else (0,):
        t.put(Shape(*_axe(size)).rot(0, 0, turn).at(0, 0, z), **more)


def _axe(size):
    """A blade that is thick at the haft and sharp at its round edge."""
    from mathutils import Vector
    verts, faces, rim = [], [], 8
    for s in (-1, 1):
        verts += [Vector((0.035 * s, -0.01, 0.07 * size)), Vector((0.035 * s, -0.01, -0.07 * size))]
    for i in range(rim + 1):
        a = math.radians(-62 + 124 * i / rim)
        verts.append(Vector((0, (-0.12 - 0.17 * math.cos(a)) * size, -math.sin(a) * 0.24 * size)))
    for side, (top, low) in enumerate(((0, 1), (2, 3))):
        edge = list(range(4, 4 + rim + 1))
        half = rim // 2
        fan = [(top, edge[i], edge[i + 1]) for i in range(half)] + [(top, edge[half], low)] + [(low, edge[i], edge[i + 1]) for i in range(half, rim)]
        faces += fan if side == 1 else [f[::-1] for f in fan]
    faces += [(0, 2, 4), (1, 4 + rim, 3), (0, 1, 3, 2)]
    faces[-3], faces[-2] = (2, 0, 4), (3, 4 + rim, 1)
    return verts, faces


def axe():
    t = Thing("axe")
    haft(t, -0.2, 0.62)
    axe_head(t, 0.5, 0.85, **METAL)
    t.put(box(0.085, 0.12, 0.15, 0.02).at(0, 0.02, 0.5), gray(0.75), **METAL)
    t.done()


def waraxe():
    t = Thing("waraxe")
    haft(t, -0.34, 0.86, 0.032, DARK_WOOD)
    axe_head(t, 0.66, 1.2, True, **METAL)
    t.put(turned([(0.05, 0), (0.07, 0.05), (0.07, 0.2), (0.05, 0.25)], 8).at(0, 0, 0.54), IRON, metal=1.0)
    t.put(cone(0.045, 0.2, 0.0, 6).at(0, 0, 0.84), **METAL)
    for s in (-1, 1):
        t.put(ball(0.03, None, None, 7, 5).at(0.062 * s, 0, 0.66), tint=SECOND, glow=0.8)
    t.done()


def hammer():
    t = Thing("hammer")
    haft(t, -0.3, 0.72, 0.034, DARK_WOOD)
    t.put(box(0.25, 0.5, 0.26, 0.045).at(0, 0, 0.74), **METAL)
    for s in (-1, 1):
        t.put(box(0.29, 0.08, 0.3, 0.03).at(0, s * 0.23, 0.74), gray(1.25), **METAL)
    t.put(box(0.28, 0.1, 0.285, 0.02).at(0, 0, 0.74), GOLD, metal=1.0)
    for s in (-1, 1):
        t.put(ball(0.045, 0.045, 0.045, 8, 6).at(s * 0.135, 0, 0.74), tint=SECOND, glow=0.8)
    t.done()


def pickaxe():
    t = Thing("pickaxe")
    haft(t, -0.22, 0.62)
    t.put(tube([(0, -0.4, 0.44), (0, -0.22, 0.56), (0, 0, 0.6), (0, 0.22, 0.56), (0, 0.38, 0.45)], [0.006, 0.036, 0.055, 0.038, 0.014], 6, up=(1, 0, 0)), **METAL)
    t.put(box(0.1, 0.13, 0.13, 0.025).at(0, 0, 0.59), gray(0.72), **METAL)
    t.done()


def spear():
    t = Thing("spear")
    haft(t, -0.62, 0.78, 0.024)
    t.put(blade(0.4, 0.13, 0.035, 0.6, 0.45).at(0, 0, 0.8), **METAL)
    t.put(turned([(0.03, 0), (0.045, 0.04), (0.035, 0.12)], 7).at(0, 0, 0.72), GOLD, metal=1.0)
    for i in range(4):
        t.put(plate([(-0.025, 0), (-0.03, -0.14), (0, -0.2), (0.03, -0.14), (0.025, 0)], 0.01).rot(-14).at(0, -0.03, 0.72).rot(0, 0, 90 * i + 45), tint=SECOND)
    t.put(cone(0.026, 0.1, 0.0, 6).rot(180).at(0, 0, -0.62), IRON, metal=1.0)
    t.done()


def staff():
    t = Thing("staff")
    t.put(tube([(0, 0, -0.62), (0.014, 0.01, -0.2), (-0.01, 0, 0.3), (0, 0, 0.68)], [0.026, 0.03, 0.028, 0.034], 7), WOOD)
    t.put(tube([(0, 0, -0.1), (0, 0, 0.09)], [0.038, 0.038], 7), LEATHER)
    for i in range(3):
        horn = tube([(0, 0, 0.64), (0, -0.12, 0.74), (0, -0.125, 0.9), (0, -0.04, 0.99)], [0.032, 0.028, 0.022, 0.008], 6, up=(1, 0, 0))
        t.put(horn.rot(0, 0, 120 * i), DARK_WOOD)
    t.put(turned([(0, 0), (0.075, 0.08), (0.065, 0.14), (0, 0.23)], 6).at(0, 0, 0.74), gray(1.3), tint=MAIN, glow=0.9, smooth=12.0)
    t.put(ring(0.04, 0.014, 8, 5).at(0, 0, 0.62), GOLD, metal=1.0)
    t.done()


def bow():
    t = Thing("bow")
    # It is held in the middle and bends to the front. The string is behind.
    points = [(0, 0.24, -0.66), (0, 0.1, -0.56), (0, -0.01, -0.3), (0, 0.0, 0.0), (0, -0.01, 0.3), (0, 0.1, 0.56), (0, 0.24, 0.66)]
    t.put(tube(points, [0.012, 0.026, 0.034, 0.036, 0.034, 0.026, 0.012], 7, up=(1, 0, 0)), tint=MAIN)
    t.put(tube([(0, 0, -0.1), (0, 0, 0.1)], [0.044, 0.044], 7), LEATHER)
    t.put(tube([(0, 0.235, -0.65), (0, 0.235, 0.65)], [0.005, 0.005], 4), "#f3ead8")
    for s in (-1, 1):
        t.put(ring(0.032, 0.012, 7, 4).rot(s * 12).at(0, -0.008, 0.28 * s), GOLD, metal=1.0)
    t.done()


def arrow():
    t = Thing("arrow")
    t.put(tube([(0, 0, -0.38), (0, 0, 0.3)], [0.013, 0.013], 5), "#c49a68")
    t.put(turned([(0.04, 0), (0.018, 0.06), (0, 0.15)], 4).at(0, 0, 0.28), tint=MAIN, metal=1.0, smooth=12.0)
    for i in range(3):
        t.put(plate([(0.0, 0.0), (0.055, -0.03), (0.055, 0.11), (0.0, 0.17)], 0.008).at(0.008, 0, -0.38).rot(0, 0, 120 * i), "#f3ead8")
    t.done()


def orb():
    t = Thing("orb")
    t.put(ball(0.15, None, None, 14, 10).at(0, 0, 0.2), gray(1.1), tint=MAIN, glow=0.55)
    t.put(ball(0.05, 0.02, 0.04, 7, 5).rot(-40, 0, 30).at(-0.06, -0.11, 0.28), "#ffffff", glow=0.6)
    for i in range(3):
        t.put(tube([(0, -0.05, 0.02), (0, -0.155, 0.08), (0, -0.165, 0.2)], [0.03, 0.022, 0.008], 6, up=(1, 0, 0)).rot(0, 0, 120 * i), GOLD, metal=1.0)
    t.put(turned([(0.08, -0.03), (0.06, 0.0), (0.03, 0.05), (0, 0.06)], 9), GOLD, metal=1.0)
    t.done()


def tome():
    t = Thing("tome")
    t.put(box(0.34, 0.1, 0.44, 0.015).at(0.01, 0, 0.22), "#f3ead8")
    for s in (-1, 1):
        t.put(box(0.38, 0.025, 0.49, 0.01).at(0, 0.06 * s, 0.22), tint=MAIN)
        for x in (0.15,):
            for z in (0.02, 0.42):
                t.put(box(0.1, 0.035, 0.1, 0.01).at(x, 0.062 * s, z), GOLD, metal=1.0)
    t.put(tube([(-0.185, 0, -0.02), (-0.185, 0, 0.46)], [0.07, 0.07], 8), gray(0.8), tint=MAIN)
    t.put(turned([(0, 0), (0.09, 0.0), (0.09, 0.015), (0, 0.03)], 8).rot(90).at(0.01, -0.07, 0.22), GOLD, metal=1.0)
    t.put(ball(0.05, 0.03, 0.05, 8, 6).at(0.01, -0.092, 0.22), tint=SECOND, glow=0.9)
    t.done()


def shield():
    t = Thing("shield")
    outline = [(-0.27, 0.3), (0, 0.36), (0.27, 0.3), (0.26, 0.0), (0.15, -0.25), (0, -0.38), (-0.15, -0.25), (-0.26, 0.0)]
    dome = lambda v: (v.x, v.y + 0.6 * v.x * v.x, v.z)
    t.put(plate(outline, 0.06, 0.03, 0.9).bend(dome), IRON, metal=1.0)
    t.put(plate([(x * 0.84, z * 0.86) for x, z in outline], 0.09, 0.03, 0.9).bend(dome), **METAL)
    t.put(box(0.05, 0.11, 0.56, 0.012).at(0, -0.005, 0.0), GOLD, metal=1.0)
    t.put(box(0.42, 0.11, 0.05, 0.012).at(0, -0.005, 0.08).bend(dome), GOLD, metal=1.0)
    t.put(turned([(0.1, 0), (0.085, 0.04), (0, 0.07)], 10).rot(90).at(0, -0.05, 0.08), GOLD, metal=1.0)
    t.put(ball(0.04, 0.03, 0.04, 8, 6).at(0, -0.12, 0.08), tint=SECOND, glow=0.8)
    t.put(ring(0.07, 0.014, 8, 4, 180).rot(0, 0, 90).at(0, 0.05, 0.0), LEATHER)
    t.done()


# ---------------------------------------------------------------- worn


def worn():
    t = Thing("cap")
    t.put(turned([(0.24, 0), (0.25, 0.05), (0.235, 0.15), (0.16, 0.25), (0, 0.29)], 12).at(0, 0, 0.05), **METAL)
    t.put(ring(0.245, 0.03, 14, 6).at(0, 0, 0.07), gray(0.66), **METAL)
    t.put(box(0.05, 0.5, 0.05, 0.015).at(0, 0, 0.34).bend(lambda v: (v.x, v.y, v.z - 2.6 * v.y * v.y)), gray(1.3), **METAL)
    for s in (-1, 1):
        t.put(box(0.05, 0.15, 0.2, 0.02).at(0.23 * s, 0.02, -0.02), gray(0.85), **METAL)
    t.put(box(0.05, 0.04, 0.17, 0.012).at(0, -0.25, 0.02), gray(1.2), **METAL)
    t.done()

    t = Thing("vest")
    t.put(box(0.5, 0.3, 0.52, 0.1, top=1.08, steps=2).at(0, 0, 0.28), **METAL)
    t.put(box(0.06, 0.05, 0.4, 0.016, top=1.4).at(0, -0.15, 0.28), gray(1.3), **METAL)
    for s in (-1, 1):
        t.put(ball(0.14, 0.15, 0.11, 10, 6).at(0.29 * s, 0, 0.47), gray(0.9), **METAL)
    t.put(box(0.48, 0.31, 0.07, 0.02).at(0, 0, 0.06), LEATHER)
    t.put(box(0.1, 0.05, 0.09, 0.015).at(0, -0.15, 0.06), GOLD, metal=1.0)
    t.put(turned([(0.1, 0), (0.13, 0.03), (0.1, 0.05)], 10).at(0, 0, 0.53), gray(0.6), **METAL)
    t.done()

    t = Thing("trousers")
    t.put(box(0.44, 0.27, 0.2, 0.06).at(0, 0, 0.46), tint=MAIN)
    t.put(box(0.46, 0.29, 0.06, 0.02).at(0, 0, 0.55), LEATHER)
    t.put(box(0.09, 0.05, 0.08, 0.015).at(0, -0.14, 0.55), GOLD, metal=1.0)
    for s in (-1, 1):
        t.put(tube([(0.11 * s, 0, 0.44), (0.13 * s, 0, 0.22), (0.135 * s, 0, 0.0)], [0.115, 0.1, 0.095], 9), gray(0.94), tint=MAIN)
        t.put(box(0.15, 0.07, 0.15, 0.03).at(0.13 * s, -0.085, 0.22), gray(1.35), **METAL)
    t.done()

    t = Thing("boots")
    for s in (-1, 1):
        x = 0.14 * s
        t.put(tube([(x, 0.03, 0.34), (x, 0.03, 0.08)], [0.1, 0.09], 9), tint=MAIN)
        t.put(box(0.17, 0.32, 0.13, 0.05, top=0.84, steps=2).at(x, -0.05, 0.075), tint=MAIN)
        t.put(box(0.18, 0.33, 0.035, 0.01).at(x, -0.05, 0.018), gray(0.45), tint=MAIN)
        t.put(ring(0.1, 0.022, 10, 5).at(x, 0.03, 0.34), gray(1.35), tint=MAIN)
        t.put(box(0.19, 0.04, 0.05, 0.01).at(x, -0.07, 0.17), LEATHER)
        t.put(box(0.05, 0.05, 0.06, 0.01).at(x, -0.085, 0.17), GOLD, metal=1.0)
    t.done()

    t = Thing("gloves")
    for s in (-1, 1):
        x = 0.16 * s
        t.put(turned([(0.075, 0.0), (0.1, 0.12), (0.095, 0.16), (0.07, 0.15)][::1], 9).at(x, 0, 0.0).bend(lambda v: (v.x, v.y, 0.16 - v.z)), gray(1.2), tint=MAIN)
        t.put(box(0.16, 0.12, 0.17, 0.045, steps=2).at(x, 0, 0.24), tint=MAIN)
        for i in range(4):
            t.put(tube([(x - 0.06 + 0.04 * i, 0, 0.3), (x - 0.062 + 0.041 * i, -0.01, 0.42 - 0.012 * abs(i - 1.5))], [0.024, 0.02], 6), tint=MAIN)
        t.put(tube([(x - 0.07 * s, -0.01, 0.22), (x - 0.13 * s, -0.03, 0.31)], [0.03, 0.022], 6), tint=MAIN)
        t.put(box(0.13, 0.04, 0.08, 0.02).at(x, -0.06, 0.26), gray(1.4), **METAL)
    t.done()

    t = Thing("ring")
    t.put(ring(0.15, 0.032, 18, 7).rot(90).at(0, 0, 0.18), **METAL)
    t.put(turned([(0.05, 0), (0.07, 0.04), (0.06, 0.06)], 8).at(0, 0, 0.32), gray(0.8), **METAL)
    t.put(turned([(0, 0), (0.075, 0.07), (0.055, 0.12), (0, 0.13)], 6).at(0, 0, 0.35), gray(1.2), tint=SECOND, glow=0.7, smooth=12.0)
    t.done()

    t = Thing("talisman")
    t.put(ring(0.19, 0.014, 18, 5).size(1, 1, 1.25).rot(90).at(0, 0.02, 0.5), GOLD, metal=1.0)
    t.put(turned([(0, 0), (0.17, 0.0), (0.17, 0.04), (0.13, 0.055), (0, 0.055)], 12).rot(90).at(0, 0.02, 0.18), GOLD, metal=1.0)
    t.put(turned([(0, 0), (0.1, 0.0), (0.075, 0.05), (0, 0.06)], 6).rot(90).at(0, -0.025, 0.18), gray(1.15), tint=MAIN, glow=0.7, smooth=12.0)
    for i in range(6):
        t.put(cone(0.025, 0.07, 0.0, 5).at(0, 0, 0.16).rot(0, 60 * i).at(0, 0, 0.18), GOLD, metal=1.0)
    t.done()


# ---------------------------------------------------------------- food and drink


def flask(name, wide):
    t = Thing(name)
    k = wide
    t.put(turned([(0.09 * k, 0), (0.17 * k, 0.05), (0.19 * k, 0.15), (0.15 * k, 0.25), (0.06, 0.31), (0.055, 0.32), (0, 0.32)], 12), gray(1.05), tint=MAIN, glow=0.4)
    t.put(turned([(0.056, 0.31), (0.058, 0.4), (0.08, 0.41), (0.08, 0.44), (0, 0.44)], 9), GLASS)
    t.put(turned([(0.045, 0), (0.052, 0.07), (0, 0.075)], 8).at(0, 0, 0.43), "#c49a68")
    t.put(ring(0.064, 0.013, 9, 4).at(0, 0, 0.34), GOLD, metal=1.0)
    t.put(ball(0.03, 0.014, 0.06, 7, 5).rot(0, 16).at(-0.09 * k, -0.15 * k, 0.17), "#ffffff", glow=0.5)
    return t


def food():
    t = flask("health_potion", 1.0)
    t.put(plate([(0, -0.05), (0.055, 0.01), (0.04, 0.045), (0, 0.025), (-0.04, 0.045), (-0.055, 0.01)], 0.03).at(0.02, -0.19, 0.13), "#ffffff", glow=0.4)
    t.done()
    t = flask("swift_potion", 0.78)
    t.put(plate([(0.03, 0.09), (-0.045, -0.01), (0.0, -0.01), (-0.03, -0.09), (0.045, 0.015), (0.0, 0.015)], 0.03).at(0.01, -0.15, 0.14), "#ffffff", glow=0.4)
    t.done()
    t = Thing("bread")
    t.put(ball(0.27, 0.15, 0.13, 12, 7).at(0, 0, 0.11), gray(1), tint=MAIN)
    for i in range(3):
        t.put(box(0.05, 0.2, 0.03, 0.01).rot(0, 0, 24).at(-0.13 + 0.13 * i, 0, 0.225 - 0.012 * abs(i - 1)), "#f5dfae")
    t.done()
    t = Thing("pie")
    t.put(turned([(0.2, 0), (0.28, 0.1), (0.3, 0.12), (0.27, 0.15), (0, 0.2)], 14), "#d9a257")
    for i in range(10):
        a = math.tau * i / 10
        t.put(ball(0.055, None, None, 7, 5).at(math.cos(a) * 0.27, math.sin(a) * 0.27, 0.135), "#e7b76c")
    t.put(turned([(0, 0), (0.2, 0), (0, 0.03)], 12).at(0, 0, 0.175), tint=MAIN)
    for i in (-1, 0, 1):
        t.put(box(0.42 - 0.08 * abs(i), 0.045, 0.025, 0.006).at(0, 0.11 * i, 0.195), "#e7b76c")
        t.put(box(0.045, 0.42 - 0.08 * abs(i), 0.025, 0.006).at(0.11 * i, 0, 0.205), "#e7b76c")
    t.done()
    t = Thing("stew")
    t.put(turned([(0.12, 0), (0.24, 0.07), (0.28, 0.18), (0.24, 0.18), (0.22, 0.12), (0, 0.12)], 13), "#8a5f3c")
    t.put(turned([(0, 0), (0.25, 0), (0, 0.02)], 13).at(0, 0, 0.15), tint=MAIN)
    for x, y, color in ((-0.1, -0.05, "#e08a3c"), (0.08, -0.1, "#7fae4b"), (0.05, 0.08, "#e9dcb8"), (-0.06, 0.1, "#e08a3c")):
        t.put(rock(0.05, 0.05, 0.035, 0.1, 3).at(x, y, 0.17), color)
    t.put(tube([(0.12, 0.05, 0.16), (0.3, 0.12, 0.34)], [0.022, 0.016], 6), "#c49a68")
    t.done()
    t = Thing("skewer")
    t.put(tube([(-0.36, 0, 0.1), (0.36, 0, 0.1)], [0.014, 0.01], 5), "#c49a68")
    for i, x in enumerate((-0.18, -0.06, 0.06, 0.18)):
        t.put(rock(0.085, 0.09, 0.085, 0.1, i + 2).at(x, 0, 0.1), None if i % 2 == 0 else "#7fae4b", tint=MAIN if i % 2 == 0 else KEEP)
    t.done()
    t = Thing("raw_meat")
    t.put(ball(0.23, 0.16, 0.13, 11, 7).rough(0.012, 3).at(0, 0, 0.12), tint=MAIN)
    t.put(ball(0.15, 0.03, 0.085, 9, 6).at(0.01, -0.145, 0.13), "#f5d9cf")
    t.put(tube([(0.17, 0, 0.14), (0.36, 0, 0.2)], [0.035, 0.03], 7), BONE)
    for y in (-0.028, 0.028):
        t.put(ball(0.038, None, None, 7, 5).at(0.37, y, 0.21), BONE)
    t.done()
    t = Thing("fruit")
    for x, y, r in ((0, -0.02, 0.15), (0.19, 0.1, 0.11), (-0.17, 0.1, 0.12)):
        t.put(ball(r, r, r * 0.92, 11, 8).at(x, y, r * 0.9), tint=MAIN, glow=0.05)
        t.put(tube([(x, y, r * 1.7), (x + 0.02, y, r * 1.7 + 0.08)], [0.012, 0.01], 5), DARK_WOOD)
        t.put(plate([(0, -0.03), (0.07, -0.02), (0.12, 0.02), (0.05, 0.035)], 0.012).rot(-30).at(x + 0.01, y, r * 1.7 + 0.05), "#6fae3f")
    t.done()
    t = Thing("mushroom")
    for x, y, high, r in ((0, 0, 0.24, 0.18), (0.2, 0.05, 0.13, 0.11)):
        t.put(tube([(x, y, 0), (x, y, high)], [r * 0.36, r * 0.28], 8), "#efe2c6")
        t.put(turned([(r * 0.3, 0), (r, 0), (r * 0.94, r * 0.42), (r * 0.5, r * 0.8), (0, r * 0.88)], 12).at(x, y, high - 0.02), tint=MAIN)
        for i in range(4):
            a = i * 1.7 - 1.6
            t.put(ball(r * 0.15, r * 0.15, r * 0.08, 7, 4).at(x + math.cos(a) * r * 0.58, y + math.sin(a) * r * 0.58, high + r * 0.64), "#fff5dd")
    t.done()
    t = Thing("treat")
    t.put(tube([(-0.16, 0, 0.1), (0.16, 0, 0.1)], [0.05, 0.05], 8), tint=MAIN)
    for sx in (-1, 1):
        for sy in (-1, 1):
            t.put(ball(0.075, None, None, 9, 6).at(0.18 * sx, 0.055 * sy, 0.1), tint=MAIN)
    for i in range(3):
        t.put(ball(0.016, None, None, 5, 4).at(-0.08 + 0.08 * i, -0.02, 0.15), "#7a4a24")
    t.done()


# ---------------------------------------------------------------- materials


def materials():
    t = Thing("wood")
    for x, z in ((-0.11, 0.1), (0.11, 0.1), (0, 0.28)):
        t.put(tube([(x, -0.3, z), (x, 0.3, z)], [0.105, 0.1], 9, up=(0, 0, 1)), tint=MAIN)
        for s in (-1, 1):
            t.put(turned([(0, 0), (0.082, 0), (0.082, 0.01), (0, 0.012)], 9).rot(90).at(x, -0.301 if s < 0 else 0.312, z), "#e6c594")
            t.put(ring(0.045, 0.006, 8, 4).rot(90).at(x, -0.313 if s < 0 else 0.313, z), "#b58a56")
    t.done()
    t = Thing("plank")
    for i, (x, turn) in enumerate(((0, 4), (0.03, -6), (-0.02, 10))):
        t.put(box(0.2, 0.68, 0.065, 0.012).rot(0, 0, turn).at(x, 0, 0.04 + 0.075 * i), gray(0.9 + 0.1 * i), tint=MAIN)
    t.done()
    t = Thing("stone")
    for x, y, r, seed in ((0, 0.04, 0.21, 3), (0.2, -0.1, 0.13, 6), (-0.19, -0.08, 0.12, 9)):
        t.put(rock(r, r * 0.9, r * 0.8, 0.14, seed, 1).at(x, y, r * 0.7), tint=MAIN, smooth=16.0, shade=0.5)
    t.done()
    t = Thing("iron_ore")
    t.put(rock(0.24, 0.21, 0.19, 0.15, 5, 1).at(0, 0, 0.17), "#6b6873", smooth=16.0, shade=0.5)
    for i, (a, up) in enumerate(((-110, 0.3), (-60, 0.5), (-85, 0.95), (-20, 0.35), (-150, 0.7), (40, 0.8))):
        c = math.cos(up)
        t.put(rock(0.07, 0.06, 0.06, 0.12, i, 0).at(math.cos(math.radians(a)) * 0.22 * c, math.sin(math.radians(a)) * 0.2 * c, 0.17 + math.sin(up) * 0.18), gray(1.2), tint=MAIN, metal=1.0, glow=0.1, smooth=12.0)
    t.done()
    t = Thing("ingot")
    for x, y, z, turn in ((-0.12, 0, 0, 0), (0.12, 0, 0, 0), (0, 0, 0.13, 0)):
        t.put(box(0.2, 0.44, 0.12, 0.016, top=0.76, top_y=0.86).rot(0, 0, turn).at(x, y, z + 0.06), smooth=15.0, **METAL)
    t.done()
    t = Thing("gem")
    t.put(turned([(0, 0), (0.2, 0.2), (0.21, 0.24), (0.13, 0.34), (0, 0.345)], 8), gray(1.1), tint=MAIN, glow=0.4, metal=0.5, smooth=10.0, shade=0.5)
    t.put(turned([(0, 0), (0.08, 0.08), (0.05, 0.13), (0, 0.135)], 6).at(0.24, -0.08, 0), gray(1.25), tint=MAIN, glow=0.4, metal=0.5, smooth=10.0)
    t.done()
    t = Thing("herb")
    for i, (roll, high) in enumerate(((0, 0.5), (18, 0.42), (-18, 0.44), (32, 0.32), (-32, 0.33))):
        stem = tube([(0, 0, 0), (0, 0, high)], [0.014, 0.008], 5)
        t.put(stem.rot(0, roll).at(0, 0, 0.02), "#4f8f3c")
        for k in range(3):
            for s in (-1, 1):
                leaf = plate([(0, 0), (0.05 * s, 0.03), (0.13 * s, 0.03), (0.06 * s, -0.025)][::s], 0.012)
                t.put(leaf.rot(0, -24 * s).at(0, 0, high * (0.35 + 0.27 * k)).rot(0, roll).at(0, 0, 0.02), gray(0.9 + 0.12 * k), tint=MAIN)
    t.put(ring(0.05, 0.02, 8, 5).at(0, 0, 0.09), "#d9b98a")
    t.done()
    t = Thing("hide")
    outline = [(-0.16, -0.3), (-0.3, -0.34), (-0.27, -0.18), (-0.2, 0.0), (-0.3, 0.16), (-0.26, 0.28), (-0.1, 0.22), (0, 0.34), (0.1, 0.22), (0.26, 0.28), (0.3, 0.16), (0.2, 0.0), (0.27, -0.18), (0.3, -0.34), (0.16, -0.3), (0, -0.26)]
    wavy = lambda v: (v.x, v.y, v.z + 0.02 * math.sin(v.x * 14) * math.cos(v.y * 11))
    t.put(plate(outline, 0.05, 0.015, 0.92).rot(-90).bend(wavy).at(0, 0, 0.05), tint=MAIN)
    t.put(plate([(x * 0.68, z * 0.68) for x, z in outline], 0.05, 0.01, 0.92).rot(-90).bend(wavy).at(0, 0, 0.065), gray(1.45), tint=MAIN)
    t.done()
    t = Thing("cloth")
    t.put(tube([(-0.26, 0, 0.13), (0.26, 0, 0.13)], [0.13, 0.13], 12), tint=MAIN)
    for s in (-1, 1):
        t.put(ring(0.075, 0.012, 10, 4).rot(0, 90).at(0.262 * s, 0, 0.13), gray(0.6), tint=MAIN)
    t.put(box(0.5, 0.3, 0.022, 0.0).at(0, -0.2, 0.012), gray(1.15), tint=MAIN)
    t.put(box(0.5, 0.05, 0.026, 0.0).at(0, -0.31, 0.012), GOLD)
    t.done()
    t = Thing("essence")
    t.put(turned([(0, 0), (0.1, 0.03), (0.16, 0.14), (0.13, 0.25), (0.06, 0.37), (0, 0.5)], 10).bend(lambda v: (v.x + 0.5 * max(v.z - 0.26, 0) ** 2 * 3, v.y, v.z)), tint=MAIN, glow=0.7, shade=0.3)
    t.put(ball(0.07, 0.07, 0.08, 9, 7).at(0, -0.1, 0.15), "#ffffff", glow=0.9)
    for x, y, z, r in ((0.2, 0, 0.3, 0.03), (-0.19, -0.03, 0.22, 0.035), (-0.12, 0.05, 0.42, 0.022)):
        t.put(rock(r, r, r * 1.3, 0.0).at(x, y, z), gray(1.4), tint=MAIN, glow=1.0)
    t.done()
    t = Thing("snare")
    t.put(ball(0.19, 0.19, 0.19, 14, 10).at(0, 0, 0.2), gray(0.9), tint=MAIN, glow=0.3)
    for spin in ((0, 0), (90, 0), (90, 90)):
        t.put(ring(0.2, 0.022, 16, 5).rot(spin[0], spin[1]).at(0, 0, 0.2), GOLD, metal=1.0)
    t.put(turned([(0, 0), (0.07, 0.0), (0.05, 0.04), (0, 0.05)], 8).rot(90).at(0, -0.195, 0.2), "#ffffff", glow=0.9)
    t.done()
    t = Thing("unknown")
    t.put(box(0.4, 0.4, 0.4, 0.05).at(0, 0, 0.2), tint=MAIN)
    for turn in (0, 90, 180, 270):
        t.put(ball(0.03, 0.02, 0.03, 6, 5).at(0, -0.2, 0.09).rot(0, 0, turn), "#ffffff")
        t.put(tube([(-0.06, -0.205, 0.27), (0, -0.21, 0.32), (0.06, -0.205, 0.26), (0, -0.21, 0.2), (0, -0.21, 0.15)], [0.02] * 5, 5).rot(0, 0, turn), "#ffffff")
    t.done()
    t = Thing("coin")
    t.put(turned([(0, 0), (0.1, 0), (0.1, 0.03), (0.08, 0.035), (0, 0.03)], 12), GOLD, metal=1.0, glow=0.15)
    t.done()


def weapons():
    for make in (sword, dagger, greatsword, axe, waraxe, hammer, pickaxe, spear, staff, bow, arrow, orb, tome, shield):
        make()


ALL = {"weapons_": weapons, "worn": worn, "food": food, "materials": materials}
