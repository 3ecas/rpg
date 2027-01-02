"""Animals. Those that hunt are heavy in front, those that flee are heavy behind."""
import math

import rigs
from kit import KEEP, MAIN, SECOND, Model, ball, box, cone, gray, plate, ring, rock, tube, turned

DARK = "#1b1720"
WHITE = "#f4efe6"
BONE = "#e9dfc4"
HOOF = "#3a2e2a"


def legs(m, front, back, wide, high, knee, thick, color=None, sock=None, paw=(0.13, 0.17, 0.07), paw_color=None, hind=1.25, tint=MAIN):
    """Four legs. Hind legs have a thigh."""
    color = color or gray(0.94)
    sock = sock or gray(0.7)
    for end, y, more in (("F", front, 1.0), ("B", back, hind)):
        name = "leg_%sL" % end
        m.both(tube([(wide, y, high + 0.02), (wide, y + (0.02 if end == "B" else 0), (high + knee) / 2 + 0.02), (wide, y, knee)], [(thick * 1.2 * more, thick * 1.45 * more), (thick * 1.1, thick * 1.25 * more), thick * 0.86], 8, up=(0, 1, 0)), color, name, tint=tint)
        m.both(tube([(wide, y, knee + 0.01), (wide, y, 0.07)], [thick * 0.84, thick * 0.7], 8), sock, "shin_%sL" % end, tint=tint)
        foot = box(paw[0], paw[1], paw[2], min(paw) * 0.35, top=0.82).at(wide, y - paw[1] * 0.16, paw[2] / 2)
        m.both(foot, paw_color or sock, "shin_%sL" % end, tint=KEEP if paw_color else tint)


def eyes(m, x, y, z, size=1.0, color=DARK, glow=0.0, turn=0.0):
    m.both(ball(0.02, 0.03 * size, 0.036 * size, 8, 6).rot(0, 0, turn).at(x, y, z), color, "head", glow=glow, shade=0.0)
    if glow == 0.0:
        m.both(ball(0.01, 0.011 * size, 0.012 * size, 6, 4).at(x + 0.013, y - 0.013 * size, z + 0.014 * size), WHITE, "head", shade=0.0)


def wolf():
    m = rigs.four_legs(Model("wolf"), 0.46, -0.26, 0.3, 0.12, 0.24, neck=(-0.34, 0.6), head=(-0.5, 0.72), tail=(0.44, 0.6), tail2=(0.66, 0.52))
    c = gray(1)
    m.add(tube([(0, -0.36, 0.56), (0, -0.2, 0.53), (0, 0.06, 0.54), (0, 0.3, 0.56), (0, 0.44, 0.58)], [(0.15, 0.17), (0.2, 0.24), (0.16, 0.18), (0.17, 0.19), (0.1, 0.12)], 10), c, "body", tint=MAIN)
    m.add(tube([(0, -0.34, 0.44), (0, -0.1, 0.38), (0, 0.2, 0.43)], [0.09, 0.12, 0.08], 8), gray(1.4), "body", tint=MAIN)
    # A mane of spikes over the shoulders.
    for i in range(5):
        for side in (-1, 0, 1):
            m.add(cone(0.06, 0.2 - 0.014 * i, around=4).rot(-118 + 5 * i, side * 24).at(side * 0.075, -0.3 + i * 0.1, 0.72 - abs(side) * 0.05 - 0.012 * i), gray(0.62), "body", tint=MAIN)
    m.add(tube([(0, -0.28, 0.58), (0, -0.42, 0.67), (0, -0.52, 0.73)], [(0.16, 0.18), (0.14, 0.15), (0.12, 0.12)], 9), c, "neck", tint=MAIN)
    m.both(cone(0.06, 0.18, around=4).rot(-140, 30).at(0.12, -0.36, 0.62), gray(0.72), "neck", tint=MAIN)
    m.add(box(0.27, 0.25, 0.23, 0.08, top=0.86, steps=2).at(0, -0.56, 0.77), c, "head", tint=MAIN)
    m.add(tube([(0, -0.64, 0.745), (0, -0.78, 0.725), (0, -0.87, 0.72)], [(0.09, 0.07), (0.07, 0.052), (0.055, 0.042)], 8), gray(1.2), "head", tint=MAIN)
    m.add(ball(0.035, 0.03, 0.028, 7, 5).at(0, -0.905, 0.74), DARK, "head")
    m.add(tube([(0, -0.62, 0.68), (0, -0.76, 0.665), (0, -0.84, 0.668)], [(0.075, 0.035), (0.055, 0.028), (0.04, 0.022)], 7), gray(1.35), "jaw", tint=MAIN)
    for y in (-0.72, -0.8):
        m.both(cone(0.014, 0.05, around=4).rot(180).at(0.05, y, 0.705), WHITE, "head")
    m.both(cone(0.07, 0.19, around=4).size(1, 0.55, 1).rot(6, 12).at(0.095, -0.52, 0.855), c, "head", tint=MAIN)
    m.both(cone(0.042, 0.12, around=4).size(1, 0.4, 1).rot(6, 12).at(0.097, -0.546, 0.865), "#5c3b40", "head")
    m.both(box(0.1, 0.14, 0.11, 0.035).at(0.125, -0.53, 0.72), gray(1.3), "head", tint=MAIN)
    eyes(m, 0.1, -0.672, 0.805, 0.9, "#ffd24a", 0.55)
    m.both(box(0.085, 0.05, 0.025, 0.008).rot(0, 22).at(0.085, -0.672, 0.845), gray(0.5), "head", tint=MAIN)
    legs(m, -0.26, 0.3, 0.12, 0.46, 0.24, 0.062)
    m.add(tube([(0, 0.42, 0.6), (0, 0.54, 0.58), (0, 0.68, 0.52)], [0.06, 0.095, 0.11], 8), c, "tail", tint=MAIN)
    m.add(tube([(0, 0.64, 0.535), (0, 0.78, 0.47), (0, 0.9, 0.44)], [0.11, 0.085, 0.02], 8), gray(0.68), "tail2", tint=MAIN)
    rigs.four_leg_moves(m, "bite", tail_up=10)
    m.export("creatures")


def fox():
    m = rigs.four_legs(Model("fox"), 0.38, -0.22, 0.24, 0.095, 0.2, neck=(-0.27, 0.48), head=(-0.37, 0.6), tail=(0.34, 0.48), tail2=(0.56, 0.46))
    c, snow = gray(1), "#f3ece0"
    m.add(tube([(0, -0.28, 0.45), (0, -0.14, 0.43), (0, 0.08, 0.44), (0, 0.24, 0.45), (0, 0.33, 0.46)], [(0.11, 0.13), (0.135, 0.15), (0.12, 0.13), (0.13, 0.145), (0.07, 0.09)], 10), c, "body", tint=MAIN)
    m.add(tube([(0, -0.3, 0.4), (0, -0.18, 0.33), (0, 0.02, 0.33)], [0.07, 0.085, 0.05], 8), snow, "body")
    m.add(tube([(0, -0.22, 0.47), (0, -0.34, 0.56), (0, -0.4, 0.62)], [(0.11, 0.12), (0.1, 0.1), (0.09, 0.09)], 9), c, "neck", tint=MAIN)
    m.add(box(0.28, 0.23, 0.22, 0.08, top=0.82, steps=2).at(0, -0.43, 0.68), c, "head", tint=MAIN)
    m.both(box(0.12, 0.15, 0.11, 0.04).rot(0, 0, 14).at(0.1, -0.48, 0.625), snow, "head")
    m.add(tube([(0, -0.52, 0.64), (0, -0.62, 0.62), (0, -0.7, 0.615)], [(0.065, 0.05), (0.045, 0.036), (0.026, 0.024)], 7), c, "head", tint=MAIN)
    m.add(ball(0.024, 0.022, 0.02, 7, 5).at(0, -0.715, 0.625), DARK, "head")
    m.add(tube([(0, -0.5, 0.595), (0, -0.65, 0.59)], [(0.05, 0.025), (0.026, 0.016)], 7), snow, "jaw")
    m.both(cone(0.075, 0.2, around=4).size(1, 0.5, 1).rot(4, 14).at(0.1, -0.4, 0.755), c, "head", tint=MAIN)
    m.both(cone(0.04, 0.085, around=4).size(1, 0.55, 1).rot(4, 14).at(0.125, -0.402, 0.87), DARK, "head")
    m.both(cone(0.045, 0.13, around=4).size(1, 0.4, 1).rot(4, 14).at(0.1, -0.424, 0.765), snow, "head")
    eyes(m, 0.095, -0.535, 0.7, 0.95)
    legs(m, -0.22, 0.24, 0.095, 0.38, 0.2, 0.05, sock="#33262a", tint=MAIN)
    for piece in ():
        pass
    m.add(tube([(0, 0.32, 0.48), (0, 0.44, 0.47), (0, 0.58, 0.46)], [0.05, 0.09, 0.125], 9), c, "tail", tint=MAIN)
    m.add(tube([(0, 0.54, 0.462), (0, 0.68, 0.46), (0, 0.76, 0.46)], [0.125, 0.125, 0.1], 9), c, "tail2", tint=MAIN)
    m.add(tube([(0, 0.75, 0.46), (0, 0.84, 0.462), (0, 0.93, 0.47)], [0.1, 0.07, 0.01], 9), snow, "tail2")
    rigs.four_leg_moves(m, "bite", tail_up=6)
    m.export("creatures")


def deer():
    m = rigs.four_legs(Model("deer"), 0.6, -0.26, 0.28, 0.1, 0.32, neck=(-0.3, 0.76), head=(-0.5, 1.12), tail=(0.38, 0.78))
    c, pale = gray(1), gray(1.55)
    m.add(tube([(0, -0.34, 0.74), (0, -0.2, 0.7), (0, 0.06, 0.7), (0, 0.28, 0.73), (0, 0.4, 0.75)], [(0.12, 0.14), (0.155, 0.19), (0.155, 0.175), (0.16, 0.18), (0.08, 0.1)], 10), c, "body", tint=MAIN)
    m.add(tube([(0, -0.28, 0.58), (0, 0.0, 0.545), (0, 0.26, 0.59)], [0.08, 0.1, 0.08], 8), pale, "body", tint=MAIN)
    for i in range(7):
        m.both(ball(0.016, 0.02, 0.016, 6, 4).at(0.105 + 0.02 * (i % 2), -0.02 + 0.065 * i * 0.9, 0.84 - 0.035 * (i % 3)), pale, "body", tint=MAIN)
    m.add(tube([(0, -0.24, 0.76), (0, -0.38, 0.94), (0, -0.48, 1.12)], [(0.12, 0.15), (0.088, 0.1), (0.078, 0.08)], 9), c, "neck", tint=MAIN)
    m.add(tube([(0, -0.34, 0.74), (0, -0.44, 0.9)], [0.085, 0.06], 8), pale, "neck", tint=MAIN)
    m.add(box(0.19, 0.22, 0.19, 0.07, top=0.88, steps=2).at(0, -0.53, 1.18), c, "head", tint=MAIN)
    m.add(tube([(0, -0.6, 1.155), (0, -0.7, 1.125), (0, -0.77, 1.11)], [(0.07, 0.065), (0.055, 0.05), (0.05, 0.045)], 8), gray(1.2), "head", tint=MAIN)
    m.add(ball(0.034, 0.02, 0.026, 7, 5).at(0, -0.805, 1.125), DARK, "head")
    m.add(tube([(0, -0.6, 1.1), (0, -0.74, 1.075)], [(0.045, 0.025), (0.032, 0.018)], 7), pale, "jaw", tint=MAIN)
    m.both(plate([(0, -0.03), (0.1, -0.045), (0.2, 0.01), (0.1, 0.045), (0, 0.03)], 0.03, 0.01).rot(0, -18, 14).at(0.08, -0.47, 1.22), c, "head", tint=MAIN)
    eyes(m, 0.086, -0.595, 1.2, 1.05)
    horn = tube([(0.05, -0.49, 1.25), (0.14, -0.42, 1.38), (0.24, -0.4, 1.5), (0.23, -0.44, 1.66)], [0.026, 0.024, 0.02, 0.008], 6)
    horn = horn + tube([(0.13, -0.43, 1.37), (0.15, -0.55, 1.44), (0.14, -0.6, 1.53)], [0.02, 0.016, 0.006], 6) + tube([(0.22, -0.4, 1.48), (0.34, -0.42, 1.56), (0.37, -0.45, 1.67)], [0.018, 0.015, 0.006], 6)
    m.both(horn, "#a98a62", "head")
    legs(m, -0.26, 0.28, 0.1, 0.6, 0.32, 0.046, paw=(0.075, 0.1, 0.07), paw_color=HOOF, hind=1.7)
    m.add(tube([(0, 0.38, 0.8), (0, 0.46, 0.76), (0, 0.5, 0.7)], [0.035, 0.05, 0.02], 7), pale, "tail", tint=MAIN)
    rigs.four_leg_moves(m, "butt", stride=1.1)
    m.export("creatures")


def goat():
    m = rigs.four_legs(Model("goat"), 0.44, -0.22, 0.24, 0.11, 0.24, neck=(-0.27, 0.6), head=(-0.42, 0.78), tail=(0.34, 0.64))
    c = gray(1)
    m.add(tube([(0, -0.3, 0.56), (0, -0.16, 0.54), (0, 0.08, 0.54), (0, 0.26, 0.56), (0, 0.35, 0.57)], [(0.13, 0.15), (0.17, 0.2), (0.17, 0.19), (0.165, 0.18), (0.09, 0.1)], 10), c, "body", tint=MAIN)
    for i in range(6):
        for s in (-1, 1):
            m.add(cone(0.075, 0.16, around=4).rot(180, s * 10).at(s * 0.1, -0.26 + i * 0.1, 0.45), gray(0.84 if i % 2 else 1.1), "body", tint=MAIN)
    m.add(tube([(0, -0.24, 0.58), (0, -0.34, 0.7), (0, -0.41, 0.8)], [(0.12, 0.14), (0.1, 0.11), (0.09, 0.09)], 9), c, "neck", tint=MAIN)
    m.add(box(0.2, 0.24, 0.2, 0.07, top=0.86, steps=2).at(0, -0.46, 0.84), c, "head", tint=MAIN)
    m.add(tube([(0, -0.54, 0.81), (0, -0.66, 0.77)], [(0.075, 0.07), (0.062, 0.055)], 8), gray(1.3), "head", tint=MAIN)
    m.both(ball(0.012, 0.01, 0.01, 5, 4).at(0.025, -0.705, 0.79), DARK, "head")
    m.add(tube([(0, -0.54, 0.75), (0, -0.65, 0.72)], [(0.05, 0.026), (0.042, 0.022)], 7), gray(1.2), "jaw", tint=MAIN)
    m.add(cone(0.035, 0.16, around=5).rot(172).at(0, -0.63, 0.72), gray(0.7), "jaw", tint=MAIN)
    # Big ribbed horns that curl back and out.
    points, sizes = [], []
    for i in range(9):
        a = math.radians(70 + i * 37)
        r = 0.135 - 0.004 * i
        points.append((0.07 + 0.016 * i + 0.0016 * i * i, -0.34 - math.cos(a) * r, 0.86 + math.sin(a) * r))
        sizes.append(0.05 - 0.0048 * i + (0.005 if i % 2 else 0.0))
    m.both(tube(points, sizes, 7, up=(1, 0, 0)), "#8d7a5c", "head")
    m.both(plate([(0, -0.025), (0.09, -0.05), (0.16, -0.05), (0.08, 0.015), (0, 0.025)], 0.03, 0.01).at(0.09, -0.43, 0.81), gray(0.9), "head", tint=MAIN)
    eyes(m, 0.09, -0.54, 0.87, 0.95, "#e8b93a")
    m.both(box(0.012, 0.03, 0.01, 0.003).at(0.108, -0.545, 0.87), DARK, "head")
    legs(m, -0.22, 0.24, 0.11, 0.44, 0.24, 0.05, paw=(0.085, 0.1, 0.07), paw_color=HOOF)
    m.add(cone(0.045, 0.13, around=5).rot(-60).at(0, 0.36, 0.62), gray(0.8), "tail", tint=MAIN)
    rigs.four_leg_moves(m, "butt")
    m.export("creatures")


def bull():
    m = rigs.four_legs(Model("bull"), 0.5, -0.3, 0.36, 0.17, 0.25, neck=(-0.42, 0.72), head=(-0.6, 0.76), tail=(0.52, 0.8), tail2=(0.58, 0.5))
    c = gray(1)
    # A hump over the shoulders, small behind.
    m.add(tube([(0, -0.46, 0.7), (0, -0.28, 0.76), (0, -0.06, 0.72), (0, 0.24, 0.68), (0, 0.48, 0.7)], [(0.2, 0.24), (0.29, 0.37), (0.27, 0.31), (0.24, 0.26), (0.17, 0.2)], 11), c, "body", tint=MAIN)
    m.add(tube([(0, -0.42, 0.98), (0, -0.24, 1.08), (0, 0.02, 0.97)], [(0.12, 0.09), (0.16, 0.12), (0.1, 0.06)], 9), gray(0.55), "body", tint=MAIN)
    for i in range(5):
        for s in (-1, 1):
            m.add(cone(0.09, 0.2, around=4).rot(178, s * 8).at(s * 0.14, -0.46 + i * 0.1, 0.52), gray(0.5 if i % 2 else 0.62), "body", tint=MAIN)
    m.add(tube([(0, -0.36, 0.74), (0, -0.52, 0.74), (0, -0.62, 0.75)], [(0.22, 0.26), (0.19, 0.21), (0.16, 0.17)], 9), gray(0.66), "neck", tint=MAIN)
    m.add(box(0.34, 0.3, 0.31, 0.1, top=1.1, steps=2).at(0, -0.68, 0.74), c, "head", tint=MAIN)
    m.add(box(0.25, 0.2, 0.19, 0.065, top=0.92, steps=2).at(0, -0.86, 0.66), gray(1.35), "head", tint=MAIN)
    m.both(ball(0.028, 0.014, 0.02, 6, 4).at(0.06, -0.96, 0.68), DARK, "head")
    m.add(ring(0.045, 0.01, 10, 5).rot(80).at(0, -0.965, 0.62), "#e2ae45", "head", metal=1.0)
    m.add(box(0.2, 0.16, 0.06, 0.02).at(0, -0.84, 0.55), gray(1.1), "jaw", tint=MAIN)
    for i in range(5):
        m.add(cone(0.07, 0.15, around=4).rot(150, (i - 2) * 14).at((i - 2) * 0.06, -0.8, 0.95), gray(0.5), "head", tint=MAIN)
    m.both(tube([(0.15, -0.66, 0.88), (0.3, -0.68, 0.9), (0.4, -0.76, 0.98), (0.4, -0.86, 1.1)], [0.062, 0.055, 0.038, 0.008], 8), BONE, "head")
    m.both(plate([(0, -0.03), (0.09, -0.06), (0.17, -0.04), (0.09, 0.03), (0, 0.03)], 0.035, 0.01).at(0.17, -0.6, 0.77), gray(0.8), "head", tint=MAIN)
    eyes(m, 0.168, -0.76, 0.79, 0.95)
    legs(m, -0.3, 0.36, 0.17, 0.5, 0.25, 0.082, paw=(0.15, 0.18, 0.09), paw_color=HOOF, hind=1.2)
    m.add(tube([(0, 0.5, 0.82), (0, 0.58, 0.72), (0, 0.6, 0.5)], [0.03, 0.022, 0.018], 6), c, "tail", tint=MAIN)
    m.add(ball(0.045, 0.045, 0.1, 7, 5).at(0, 0.6, 0.42), gray(0.45), "tail2", tint=MAIN)
    rigs.four_leg_moves(m, "butt", heavy=1.3)
    m.export("creatures")


def boar():
    m = rigs.four_legs(Model("boar"), 0.32, -0.24, 0.24, 0.13, 0.17, neck=(-0.34, 0.46), head=(-0.42, 0.46), tail=(0.38, 0.5))
    c = gray(1)
    m.add(tube([(0, -0.38, 0.46), (0, -0.2, 0.47), (0, 0.06, 0.44), (0, 0.26, 0.43), (0, 0.38, 0.44)], [(0.19, 0.2), (0.23, 0.27), (0.21, 0.23), (0.18, 0.2), (0.1, 0.12)], 11), c, "body", tint=MAIN)
    for i in range(8):
        m.add(cone(0.045, 0.16 - abs(i - 2.5) * 0.012, around=4).rot(-34).at(0, -0.34 + i * 0.085, 0.7 - 0.006 * i * i * 0.9), gray(0.42), "body", tint=MAIN)
    m.add(tube([(0, -0.34, 0.46), (0, -0.48, 0.44), (0, -0.56, 0.42)], [(0.18, 0.19), (0.16, 0.165), (0.12, 0.12)], 10), gray(1.05), "head", tint=MAIN)
    m.add(tube([(0, -0.54, 0.41), (0, -0.66, 0.38), (0, -0.73, 0.37)], [(0.1, 0.095), (0.08, 0.075), (0.078, 0.07)], 9), gray(1.15), "head", tint=MAIN)
    m.add(turned([(0.08, 0), (0.086, 0.02), (0.08, 0.035)], 10).rot(90).at(0, -0.735, 0.37), "#b5807a", "head")
    m.both(ball(0.018, 0.01, 0.024, 6, 4).at(0.03, -0.772, 0.375), DARK, "head")
    m.add(tube([(0, -0.52, 0.32), (0, -0.68, 0.3)], [(0.075, 0.035), (0.055, 0.028)], 7), gray(0.85), "jaw", tint=MAIN)
    m.both(tube([(0.06, -0.64, 0.31), (0.115, -0.69, 0.34), (0.125, -0.7, 0.46)], [0.026, 0.024, 0.006], 6), BONE, "jaw")
    m.both(cone(0.065, 0.16, around=4).size(1, 0.5, 1).rot(-10, 24).at(0.12, -0.4, 0.6), gray(0.8), "head", tint=MAIN)
    eyes(m, 0.118, -0.55, 0.49, 0.85, "#e05a30", 0.4)
    legs(m, -0.24, 0.24, 0.13, 0.32, 0.17, 0.058, paw=(0.1, 0.12, 0.07), paw_color=HOOF)
    m.add(tube([(0, 0.38, 0.52), (0.03, 0.44, 0.54), (0, 0.48, 0.5), (-0.02, 0.5, 0.45)], [0.018, 0.016, 0.014, 0.01], 6), c, "tail", tint=MAIN)
    rigs.four_leg_moves(m, "butt", stride=1.1, heavy=0.9)
    m.export("creatures")


def rabbit():
    m = rigs.four_legs(Model("rabbit"), 0.26, -0.18, 0.2, 0.1, 0.13, neck=(-0.2, 0.42), head=(-0.26, 0.5), tail=(0.36, 0.34))
    c, snow = gray(1), "#f6efe4"
    m.add(tube([(0, -0.24, 0.36), (0, -0.08, 0.34), (0, 0.14, 0.33), (0, 0.3, 0.3)], [(0.14, 0.15), (0.18, 0.19), (0.22, 0.235), (0.13, 0.14)], 11), c, "body", tint=MAIN)
    m.add(tube([(0, -0.24, 0.28), (0, 0.02, 0.2)], [0.1, 0.13], 8), snow, "body")
    m.add(box(0.33, 0.31, 0.3, 0.12, top=0.86, steps=3).at(0, -0.31, 0.6), c, "head", tint=MAIN)
    m.both(ball(0.085, 0.06, 0.07, 8, 6).at(0.055, -0.45, 0.535), snow, "head")
    m.add(box(0.045, 0.03, 0.03, 0.01).at(0, -0.505, 0.58), "#d98a8f", "head")
    m.add(box(0.06, 0.025, 0.055, 0.008).at(0, -0.48, 0.475), WHITE, "head")
    for turn, lean, x in ((10, -12, 0.08), (-18, -26, -0.08)):
        m.add(tube([(0, 0, 0), (0, 0.02, 0.18), (0, 0.05, 0.36)], [(0.05, 0.03), (0.07, 0.032), (0.025, 0.018)], 8, up=(0, 1, 0)).rot(lean, turn).at(x, -0.24, 0.72), c, "head", tint=MAIN)
        m.add(tube([(0, -0.02, 0.04), (0, -0.004, 0.18), (0, 0.025, 0.3)], [(0.028, 0.018), (0.042, 0.018), (0.016, 0.01)], 7, up=(0, 1, 0)).rot(lean, turn).at(x, -0.24, 0.72), "#dda3a3", "head")
    eyes(m, 0.145, -0.41, 0.63, 1.35)
    m.both(tube([(0.1, -0.19, 0.27), (0.1, -0.2, 0.14), (0.1, -0.22, 0.05)], [0.06, 0.05, 0.05], 8), gray(0.95), "leg_FL", tint=MAIN)
    m.both(ball(0.11, 0.16, 0.15, 9, 7).at(0.15, 0.17, 0.25), gray(1.06), "leg_BL", tint=MAIN)
    m.both(box(0.1, 0.34, 0.08, 0.03, top=0.85).at(0.15, 0.08, 0.045), gray(1.15), "shin_BL", tint=MAIN)
    m.add(ball(0.1, 0.1, 0.1, 9, 7).at(0, 0.41, 0.36), snow, "tail")
    rigs.four_leg_moves(m, "butt", hop=True)
    m.export("creatures")


def rat():
    m = rigs.four_legs(Model("rat"), 0.22, -0.2, 0.22, 0.11, 0.12, neck=(-0.26, 0.32), head=(-0.34, 0.34), tail=(0.38, 0.26), tail2=(0.66, 0.16))
    c, pink = gray(1), "#d79a94"
    m.add(tube([(0, -0.3, 0.32), (0, -0.08, 0.33), (0, 0.16, 0.33), (0, 0.36, 0.28)], [(0.13, 0.14), (0.19, 0.2), (0.22, 0.23), (0.11, 0.12)], 10), c, "body", tint=MAIN)
    for i in range(6):
        m.add(cone(0.05, 0.13, around=4).rot(-60, 20 * (-1 if i % 2 else 1)).at(0.03 * (-1 if i % 2 else 1), -0.16 + i * 0.09, 0.52 - 0.004 * i * i), gray(0.6), "body", tint=MAIN)
    m.add(tube([(0, -0.3, 0.36), (0, -0.46, 0.36), (0, -0.62, 0.31), (0, -0.72, 0.29)], [(0.135, 0.13), (0.14, 0.13), (0.08, 0.075), (0.035, 0.033)], 9), c, "head", tint=MAIN)
    m.add(ball(0.03, 0.026, 0.026, 7, 5).at(0, -0.75, 0.3), pink, "head")
    m.add(box(0.05, 0.025, 0.07, 0.008).at(0, -0.67, 0.225), BONE, "head")
    m.add(tube([(0, -0.5, 0.26), (0, -0.64, 0.24)], [(0.06, 0.03), (0.03, 0.018)], 7), pink, "jaw")
    m.both(turned([(0.0, 0), (0.1, 0.006), (0.11, 0.02), (0.1, 0.03), (0, 0.03)], 10).rot(66, 0, 26).at(0.12, -0.38, 0.5), pink, "head")
    eyes(m, 0.105, -0.53, 0.4, 0.95, "#ff4a3c", 0.7)
    for i in range(3):
        m.both(box(0.16, 0.006, 0.006, 0.0).rot(0, -14 + 14 * i, -20).at(0.11, -0.68, 0.29), "#2a2226", "head")
    legs(m, -0.2, 0.22, 0.11, 0.22, 0.12, 0.05, sock=pink, paw=(0.1, 0.15, 0.045), paw_color=pink, tint=MAIN)
    m.add(tube([(0, 0.36, 0.27), (0, 0.5, 0.2), (0, 0.67, 0.16)], [0.045, 0.034, 0.028], 7), pink, "tail")
    m.add(tube([(0, 0.66, 0.16), (0.03, 0.82, 0.14), (0, 0.98, 0.2)], [0.028, 0.02, 0.008], 6), pink, "tail2")
    rigs.four_leg_moves(m, "bite", stride=1.3, heavy=0.7)
    m.export("creatures")


def bear():
    m = rigs.four_legs(Model("bear"), 0.44, -0.34, 0.36, 0.2, 0.24, neck=(-0.46, 0.66), head=(-0.62, 0.7), tail=(0.54, 0.66))
    c = gray(1)
    m.add(tube([(0, -0.48, 0.64), (0, -0.28, 0.68), (0, 0.02, 0.66), (0, 0.32, 0.66), (0, 0.52, 0.62)], [(0.22, 0.24), (0.31, 0.35), (0.3, 0.32), (0.29, 0.32), (0.16, 0.18)], 12), c, "body", tint=MAIN)
    m.add(tube([(0, -0.4, 0.94), (0, -0.24, 0.98), (0, -0.02, 0.92)], [(0.12, 0.06), (0.17, 0.09), (0.12, 0.05)], 9), gray(0.78), "body", tint=MAIN)
    m.add(tube([(0, -0.4, 0.68), (0, -0.56, 0.7)], [(0.22, 0.23), (0.19, 0.19)], 9), c, "neck", tint=MAIN)
    m.add(box(0.38, 0.32, 0.33, 0.12, top=0.86, steps=3).at(0, -0.7, 0.75), c, "head", tint=MAIN)
    m.add(box(0.19, 0.2, 0.15, 0.055, top=0.84, steps=2).at(0, -0.9, 0.68), gray(1.5), "head", tint=MAIN)
    m.add(box(0.085, 0.05, 0.055, 0.02).at(0, -1.0, 0.73), DARK, "head")
    m.add(box(0.16, 0.17, 0.055, 0.02).at(0, -0.88, 0.585), gray(1.3), "jaw", tint=MAIN)
    m.both(cone(0.018, 0.055, around=5).rot(180).at(0.05, -0.96, 0.63), WHITE, "head")
    m.both(ball(0.075, 0.045, 0.075, 9, 6).at(0.145, -0.64, 0.92), c, "head", tint=MAIN)
    m.both(ball(0.045, 0.03, 0.045, 8, 5).at(0.145, -0.672, 0.92), gray(1.4), "head", tint=MAIN)
    eyes(m, 0.1, -0.86, 0.8, 0.85)
    m.both(box(0.08, 0.04, 0.03, 0.01).rot(0, 16).at(0.095, -0.855, 0.84), gray(0.6), "head", tint=MAIN)
    legs(m, -0.34, 0.36, 0.2, 0.44, 0.24, 0.115, paw=(0.23, 0.27, 0.1), hind=1.12)
    for end, y in (("F", -0.34), ("B", 0.36)):
        for i in range(4):
            m.both(cone(0.016, 0.075, around=5).rot(78).at(0.125 + 0.05 * i, y - 0.17, 0.035), BONE, "shin_%sL" % end)
    m.add(ball(0.07, None, None, 8, 6).at(0, 0.58, 0.7), c, "tail", tint=MAIN)
    rigs.four_leg_moves(m, "bite", heavy=1.35)
    m.export("creatures")


def camel():
    m = rigs.four_legs(Model("camel"), 0.64, -0.3, 0.34, 0.13, 0.34, neck=(-0.4, 0.82), head=(-0.66, 1.26), tail=(0.46, 0.86), tail2=(0.5, 0.64))
    c = gray(1)
    m.add(tube([(0, -0.42, 0.8), (0, -0.22, 0.8), (0, 0.08, 0.79), (0, 0.32, 0.81), (0, 0.46, 0.82)], [(0.15, 0.17), (0.2, 0.22), (0.21, 0.22), (0.19, 0.2), (0.1, 0.12)], 11), c, "body", tint=MAIN)
    for y in (-0.16, 0.16):
        m.add(ball(0.13, 0.14, 0.24, 10, 7).at(0, y, 1.0), gray(0.86), "body", tint=MAIN)
        m.add(cone(0.06, 0.1, around=6).at(0, y, 1.2), gray(0.55), "body", tint=MAIN)
    m.add(box(0.46, 0.2, 0.05, 0.015).at(0, 0.0, 0.99).bend(lambda v: (v.x, v.y, v.z - 1.5 * v.x * v.x)), "#a8473c", "body")
    m.both(box(0.03, 0.2, 0.22, 0.01).at(0.215, 0, 0.82), "#a8473c", "body")
    m.both(box(0.034, 0.2, 0.035, 0.01).at(0.216, 0, 0.74), "#e7bc5a", "body")
    m.add(tube([(0, -0.34, 0.82), (0, -0.52, 0.78), (0, -0.62, 0.92), (0, -0.64, 1.12), (0, -0.66, 1.26)], [(0.13, 0.14), (0.105, 0.11), (0.09, 0.095), (0.078, 0.08), (0.075, 0.075)], 9, up=(0, 1, 0)), c, "neck", tint=MAIN)
    m.add(box(0.19, 0.24, 0.19, 0.07, top=0.88, steps=2).at(0, -0.72, 1.3), c, "head", tint=MAIN)
    m.add(box(0.15, 0.2, 0.13, 0.05, top=0.86, steps=2).at(0, -0.9, 1.25), gray(1.25), "head", tint=MAIN)
    m.both(ball(0.014, 0.01, 0.012, 5, 4).at(0.035, -1.0, 1.285), DARK, "head")
    m.add(box(0.13, 0.17, 0.05, 0.018).at(0, -0.89, 1.165), gray(1.1), "jaw", tint=MAIN)
    m.both(cone(0.035, 0.085, around=5).rot(-12, 24).at(0.08, -0.65, 1.38), c, "head", tint=MAIN)
    m.add(ball(0.08, 0.08, 0.05, 8, 5).at(0, -0.7, 1.405), gray(0.55), "head", tint=MAIN)
    eyes(m, 0.092, -0.8, 1.33, 1.0)
    m.both(box(0.03, 0.06, 0.016, 0.005).at(0.1, -0.8, 1.365), gray(0.7), "head", tint=MAIN)
    legs(m, -0.3, 0.34, 0.13, 0.64, 0.34, 0.056, paw=(0.13, 0.17, 0.06), hind=1.5)
    m.add(tube([(0, 0.45, 0.86), (0, 0.51, 0.76), (0, 0.52, 0.62)], [0.025, 0.02, 0.018], 6), c, "tail", tint=MAIN)
    m.add(ball(0.03, 0.03, 0.06, 6, 5).at(0, 0.52, 0.58), gray(0.5), "tail2", tint=MAIN)
    rigs.four_leg_moves(m, "bite", heavy=1.2)
    m.export("creatures")


def lizard():
    m = rigs.four_legs(Model("lizard"), 0.24, -0.26, 0.26, 0.2, 0.12, neck=(-0.36, 0.3), head=(-0.46, 0.31), tail=(0.38, 0.28), tail2=(0.72, 0.18))
    c, belly = gray(1), gray(1.5)
    m.add(tube([(0, -0.38, 0.3), (0, -0.16, 0.29), (0, 0.12, 0.29), (0, 0.4, 0.28)], [(0.13, 0.11), (0.2, 0.155), (0.2, 0.155), (0.12, 0.1)], 10), c, "body", tint=MAIN)
    m.add(tube([(0, -0.36, 0.23), (0, 0.0, 0.19), (0, 0.34, 0.21)], [(0.09, 0.05), (0.15, 0.06), (0.08, 0.05)], 8), belly, "body", tint=MAIN)
    for i in range(8):
        m.add(cone(0.045, 0.13 - abs(i - 3) * 0.012, around=4).size(0.6, 1, 1).rot(-26).at(0, -0.34 + i * 0.1, 0.41 - abs(i - 3) * 0.008), gray(0.55), "body", tint=MAIN)
    m.add(tube([(0, -0.34, 0.31), (0, -0.46, 0.32)], [(0.12, 0.105), (0.12, 0.1)], 9), c, "neck", tint=MAIN)
    m.add(tube([(0, -0.44, 0.34), (0, -0.56, 0.35), (0, -0.72, 0.32), (0, -0.82, 0.305)], [(0.13, 0.085), (0.15, 0.1), (0.11, 0.065), (0.07, 0.04)], 9), c, "head", tint=MAIN)
    m.add(tube([(0, -0.46, 0.265), (0, -0.66, 0.255), (0, -0.8, 0.258)], [(0.12, 0.035), (0.11, 0.032), (0.065, 0.024)], 8), belly, "jaw", tint=MAIN)
    for i in range(4):
        m.both(cone(0.013, 0.04, around=4).rot(180).at(0.115 - 0.014 * i, -0.62 - 0.055 * i, 0.3), WHITE, "head")
    m.both(cone(0.035, 0.12, around=5).rot(-64, 20).at(0.085, -0.46, 0.41), BONE, "head")
    m.both(ball(0.05, 0.055, 0.045, 8, 6).at(0.1, -0.58, 0.42), gray(0.9), "head", tint=MAIN)
    m.both(ball(0.02, 0.032, 0.034, 8, 6).at(0.136, -0.6, 0.425), "#ffcf3f", "head", glow=0.5)
    m.both(box(0.012, 0.01, 0.05, 0.003).at(0.155, -0.605, 0.425), DARK, "head")
    for end, y in (("F", -0.26), ("B", 0.26)):
        m.both(tube([(0.15, y, 0.27), (0.27, y + 0.01, 0.25), (0.3, y, 0.14)], [0.07, 0.062, 0.05], 8), c, "leg_%sL" % end, tint=MAIN)
        m.both(tube([(0.3, y, 0.15), (0.31, y, 0.05)], [0.05, 0.045], 8), gray(0.9), "shin_%sL" % end, tint=MAIN)
        m.both(box(0.15, 0.18, 0.045, 0.015).at(0.32, y - 0.05, 0.025), gray(0.85), "shin_%sL" % end, tint=MAIN)
        for i in range(3):
            m.both(cone(0.014, 0.06, around=4).rot(82).at(0.27 + 0.05 * i, y - 0.13, 0.025), BONE, "shin_%sL" % end)
    m.add(tube([(0, 0.34, 0.29), (0, 0.54, 0.24), (0, 0.74, 0.18)], [(0.115, 0.1), (0.085, 0.075), (0.065, 0.055)], 8), c, "tail", tint=MAIN)
    m.add(tube([(0, 0.72, 0.18), (0.02, 0.94, 0.12), (0, 1.14, 0.12)], [(0.065, 0.055), (0.04, 0.035), (0.01, 0.01)], 8), gray(0.9), "tail2", tint=MAIN)
    for i in range(4):
        m.add(cone(0.032, 0.075, around=4).size(0.6, 1, 1).rot(-36).at(0, 0.48 + i * 0.09, 0.32 - 0.027 * i), gray(0.55), "tail", tint=MAIN)
    rigs.four_leg_moves(m, "bite", sprawl=22)
    m.export("creatures")


def drake():
    """A dragon: the body of a big cat, a snake's neck and the wings of a bat."""
    m = rigs.four_legs(Model("drake"), 0.5, -0.3, 0.34, 0.2, 0.26, neck=(-0.42, 0.74), head=(-0.78, 1.14), tail=(0.5, 0.64), tail2=(0.96, 0.46), wing=(0.14, -0.16, 0.9, 0.62))
    c, belly, spike = gray(1), gray(1.7), gray(0.42)
    m.add(tube([(0, -0.44, 0.72), (0, -0.24, 0.7), (0, 0.08, 0.66), (0, 0.34, 0.66), (0, 0.52, 0.65)], [(0.19, 0.22), (0.27, 0.31), (0.23, 0.25), (0.23, 0.25), (0.13, 0.15)], 12), c, "body", tint=MAIN)
    for i in range(7):
        m.add(box(0.3 - abs(i - 2) * 0.025, 0.11, 0.07, 0.025).rot(-8 + i * 3).at(0, -0.46 + i * 0.13, 0.49 - 0.035 * math.sin(i * 0.6) + (0.05 if i == 0 else 0)), belly, "body", tint=MAIN)
    for i in range(7):
        m.add(cone(0.065, 0.2 - abs(i - 2) * 0.014, around=4).size(0.55, 1, 1).rot(-28).at(0, -0.4 + i * 0.135, 0.94 - 0.018 * i), spike, "body", tint=MAIN)
    m.add(tube([(0, -0.36, 0.76), (0, -0.54, 0.86), (0, -0.66, 1.0), (0, -0.78, 1.14)], [(0.18, 0.21), (0.135, 0.15), (0.115, 0.12), (0.11, 0.11)], 10), c, "neck", tint=MAIN)
    for i in range(4):
        m.add(cone(0.05, 0.15, around=4).size(0.55, 1, 1).rot(-64 + 4 * i).at(0, -0.4 - i * 0.1, 0.98 + i * 0.085), spike, "neck", tint=MAIN)
        m.add(box(0.2 - 0.02 * i, 0.06, 0.1, 0.02).rot(-44).at(0, -0.58 - i * 0.075, 0.74 + i * 0.105), belly, "neck", tint=MAIN)
    m.add(box(0.3, 0.3, 0.22, 0.08, top=0.84, steps=2).at(0, -0.88, 1.2), c, "head", tint=MAIN)
    m.add(tube([(0, -0.98, 1.18), (0, -1.14, 1.15), (0, -1.28, 1.14)], [(0.12, 0.085), (0.1, 0.065), (0.085, 0.055)], 9), c, "head", tint=MAIN)
    m.both(ball(0.03, 0.035, 0.03, 7, 5).at(0.055, -1.29, 1.19), gray(0.8), "head", tint=MAIN)
    m.both(ball(0.014, 0.012, 0.014, 5, 4).at(0.058, -1.325, 1.195), "#ff8a3a", "head", glow=0.8)
    m.add(tube([(0, -0.88, 1.09), (0, -1.1, 1.06), (0, -1.25, 1.065)], [(0.12, 0.045), (0.09, 0.036), (0.07, 0.028)], 8), belly, "jaw", tint=MAIN)
    for i in range(4):
        m.both(cone(0.017, 0.06, around=4).rot(180).at(0.1 - 0.008 * i, -1.04 - 0.07 * i, 1.115), WHITE, "head")
        m.both(cone(0.014, 0.045, around=4).at(0.082 - 0.006 * i, -1.06 - 0.06 * i, 1.08), WHITE, "jaw")
    m.both(tube([(0.1, -0.8, 1.28), (0.16, -0.64, 1.38), (0.19, -0.5, 1.52)], [0.048, 0.034, 0.006], 7), BONE, "head")
    m.both(cone(0.03, 0.12, around=5).rot(-70, 44).at(0.15, -0.8, 1.18), BONE, "head")
    m.both(ball(0.02, 0.042, 0.032, 8, 6).rot(0, 0, 14).at(0.135, -0.97, 1.235), "#ffc832", "head", glow=1.0)
    m.both(box(0.02, 0.012, 0.05, 0.003).at(0.148, -0.975, 1.235), DARK, "head")
    m.both(box(0.06, 0.14, 0.04, 0.012).rot(14, 20).at(0.122, -0.95, 1.285), gray(0.6), "head", tint=MAIN)
    legs(m, -0.3, 0.34, 0.2, 0.5, 0.26, 0.092, paw=(0.2, 0.24, 0.09), hind=1.45)
    for end, y in (("F", -0.3), ("B", 0.34)):
        for i in range(3):
            m.both(cone(0.022, 0.1, around=5).rot(82).at(0.14 + 0.06 * i, y - 0.15, 0.035), BONE, "shin_%sL" % end)
    # The wing: an arm, a hand and skin with a ragged end between long fingers.
    m.both(tube([(0.12, -0.16, 0.88), (0.44, -0.2, 0.97), (0.78, -0.2, 0.92)], [0.065, 0.045, 0.042], 8), c, "wing_L", tint=MAIN)
    skin = plate([(0.1, 0.16), (0.44, 0.2), (0.78, 0.2), (0.74, -0.34), (0.58, -0.28), (0.42, -0.42), (0.28, -0.32), (0.12, -0.3)], 0.02, 0.01, 0.92)
    lie = lambda v: (v.x, -v.z, 0.9 + 0.06 * math.sin(v.x * 3) + v.y)
    m.both(skin.bend(lie), gray(0.6), "wing_L", tint=MAIN)
    m.both(tube([(0.76, -0.2, 0.92), (1.1, -0.24, 0.98), (1.42, -0.08, 0.94)], [0.042, 0.03, 0.01], 7), c, "tip_L", tint=MAIN)
    m.both(tube([(0.77, -0.2, 0.92), (1.02, 0.1, 0.95), (1.16, 0.34, 0.92)], [0.03, 0.022, 0.008], 6), c, "tip_L", tint=MAIN)
    m.both(tube([(0.76, -0.19, 0.92), (0.78, 0.1, 0.94), (0.74, 0.35, 0.92)], [0.03, 0.022, 0.008], 6), c, "tip_L", tint=MAIN)
    outer = plate([(0.76, 0.2), (1.1, 0.24), (1.42, 0.08), (1.3, -0.06), (1.26, -0.2), (1.16, -0.34), (1.0, -0.26), (0.88, -0.27), (0.74, -0.35)], 0.02, 0.01, 0.92)
    m.both(outer.bend(lambda v: (v.x, -v.z, 0.935 + v.y)), gray(0.55), "tip_L", tint=MAIN)
    m.both(cone(0.025, 0.1, around=5).rot(30, 10).at(0.78, -0.24, 0.94), BONE, "tip_L")
    m.add(tube([(0, 0.48, 0.66), (0, 0.72, 0.56), (0, 0.98, 0.46)], [(0.14, 0.15), (0.1, 0.1), (0.075, 0.075)], 9), c, "tail", tint=MAIN)
    m.add(tube([(0, 0.96, 0.465), (0.03, 1.22, 0.4), (0, 1.46, 0.44)], [0.075, 0.05, 0.03], 8), c, "tail2", tint=MAIN)
    for i in range(5):
        m.add(cone(0.045, 0.12, around=4).size(0.55, 1, 1).rot(-44).at(0, 0.58 + i * 0.1, 0.74 - 0.044 * i), spike, "tail", tint=MAIN)
    m.add(plate([(-0.12, 0.02), (0, 0.3), (0.12, 0.02), (0, -0.04)], 0.05, 0.015).rot(-74).at(0, 1.44, 0.44), spike, "tail2", tint=MAIN)
    rigs.four_leg_moves(m, "bite", heavy=1.3)
    m.export("creatures")


def turtle():
    m = rigs.four_legs(Model("turtle"), 0.2, -0.26, 0.26, 0.26, 0.1, neck=(-0.34, 0.24), head=(-0.48, 0.28), tail=(0.42, 0.18))
    c = gray(1)
    # A shell of plates.
    m.add(turned([(0.36, 0), (0.42, 0.03), (0.42, 0.08), (0.37, 0.19), (0.25, 0.3), (0.1, 0.35), (0, 0.36)], 12).size(1, 1.1, 1).at(0, 0.02, 0.18), c, "body", tint=MAIN, smooth=24)
    m.add(ring(0.415, 0.035, 14, 6, flat=0.8).size(1, 1.1, 1).at(0, 0.02, 0.225), gray(0.6), "body", tint=MAIN)
    m.add(turned([(0.12, 0), (0.1, 0.05), (0, 0.06)], 6).at(0, 0.02, 0.51), gray(1.35), "body", tint=MAIN, smooth=20)
    for i in range(6):
        a = math.tau * i / 6 + 0.52
        m.add(turned([(0.115, 0), (0.095, 0.045), (0, 0.055)], 6).rot(0, 40).rot(0, 0, math.degrees(a)).at(math.cos(a) * 0.26, math.sin(a) * 0.29 + 0.02, 0.415), gray(1.3 if i % 2 else 1.15), "body", tint=MAIN, smooth=20)
    skin = "#8fa05c"
    m.add(box(0.6, 0.68, 0.08, 0.03).at(0, 0.02, 0.17), "#d8c48c", "body")
    m.add(tube([(0, -0.3, 0.23), (0, -0.44, 0.26), (0, -0.52, 0.3)], [0.1, 0.085, 0.085], 9), skin, "neck")
    m.add(box(0.23, 0.26, 0.19, 0.07, top=0.84, steps=2).at(0, -0.6, 0.34), skin, "head")
    m.add(box(0.13, 0.08, 0.08, 0.02, top=0.8).at(0, -0.72, 0.32), "#c9b36a", "head")
    m.add(box(0.19, 0.2, 0.045, 0.015).at(0, -0.6, 0.235), "#a8b573", "jaw")
    eyes(m, 0.105, -0.66, 0.375, 1.0)
    for end, y, turn in (("F", -0.26, -18), ("B", 0.28, 18)):
        m.both(tube([(0.22, y, 0.2), (0.36, y, 0.16), (0.4, y, 0.08)], [0.085, 0.082, 0.072], 8), skin, "leg_%sL" % end)
        m.both(box(0.16, 0.18, 0.07, 0.025, top=0.85).rot(0, 0, turn).at(0.41, y - 0.03, 0.04), "#7d8d4e", "shin_%sL" % end)
        for i in range(3):
            m.both(cone(0.014, 0.045, around=4).rot(84).at(0.37 + 0.045 * i, y - 0.11, 0.025), BONE, "shin_%sL" % end)
    m.add(cone(0.055, 0.18, around=6).rot(-100).at(0, 0.44, 0.2), skin, "tail")
    rigs.four_leg_moves(m, "bite", stride=0.8, heavy=1.7, sprawl=12)
    m.export("creatures")


def toad():
    m = rigs.four_legs(Model("toad"), 0.22, -0.18, 0.2, 0.24, 0.12, neck=(-0.2, 0.3), head=(-0.24, 0.34), tail=(0.36, 0.2))
    c, belly = gray(1), gray(1.6)
    m.add(tube([(0, -0.24, 0.32), (0, -0.02, 0.3), (0, 0.2, 0.25), (0, 0.36, 0.2)], [(0.24, 0.19), (0.31, 0.25), (0.28, 0.21), (0.14, 0.11)], 12), c, "body", tint=MAIN)
    m.add(ball(0.27, 0.29, 0.17, 11, 7).at(0, -0.08, 0.2), belly, "body", tint=MAIN)
    for x, y, z, r in ((0.12, 0.0, 0.53, 0.045), (-0.14, 0.08, 0.5, 0.055), (0.05, 0.2, 0.45, 0.04), (0.2, 0.12, 0.43, 0.045), (-0.05, -0.08, 0.55, 0.035), (-0.22, -0.04, 0.44, 0.04)):
        m.add(ball(r, r, r * 0.7, 7, 5).at(x, y, z), gray(0.66), "body", tint=MAIN)
    m.add(tube([(0, -0.18, 0.4), (0, -0.34, 0.39), (0, -0.46, 0.36)], [(0.26, 0.13), (0.27, 0.115), (0.19, 0.075)], 12), c, "head", tint=MAIN)
    m.add(tube([(0, -0.16, 0.3), (0, -0.34, 0.285), (0, -0.45, 0.29)], [(0.25, 0.06), (0.255, 0.05), (0.18, 0.035)], 11), belly, "jaw", tint=MAIN)
    m.add(box(0.44, 0.2, 0.02, 0.008).at(0, -0.34, 0.325), "#8b3b46", "jaw")
    m.both(ball(0.085, 0.085, 0.085, 9, 7).at(0.15, -0.28, 0.53), gray(0.9), "head", tint=MAIN)
    m.both(ball(0.064, 0.05, 0.064, 9, 7).at(0.165, -0.325, 0.54), "#ffcb3d", "head", glow=0.35)
    m.both(box(0.07, 0.02, 0.022, 0.008).at(0.168, -0.373, 0.54), DARK, "head")
    m.both(ball(0.012, 0.01, 0.01, 5, 4).at(0.04, -0.51, 0.4), DARK, "head")
    m.both(tube([(0.22, -0.18, 0.26), (0.32, -0.2, 0.18), (0.3, -0.22, 0.08)], [0.075, 0.062, 0.05], 8), c, "leg_FL", tint=MAIN)
    m.both(box(0.16, 0.16, 0.04, 0.014).at(0.31, -0.28, 0.022), gray(0.9), "shin_FL", tint=MAIN)
    m.both(ball(0.12, 0.2, 0.14, 9, 7).rot(-20).at(0.3, 0.16, 0.2), c, "leg_BL", tint=MAIN)
    m.both(box(0.15, 0.32, 0.045, 0.015, top=0.9).rot(0, 0, -14).at(0.36, 0.06, 0.025), gray(0.85), "shin_BL", tint=MAIN)
    rigs.four_leg_moves(m, "bite", hop=True, heavy=1.1)
    m.export("creatures")


def seal():
    m = rigs.four_legs(Model("seal"), 0.24, -0.2, 0.34, 0.2, 0.12, neck=(-0.24, 0.34), head=(-0.36, 0.56), tail=(0.46, 0.16), tail2=(0.66, 0.1))
    c = gray(1)
    m.add(tube([(0, -0.24, 0.32), (0, -0.06, 0.28), (0, 0.18, 0.23), (0, 0.48, 0.16)], [(0.2, 0.22), (0.25, 0.25), (0.22, 0.2), (0.12, 0.11)], 12), c, "body", tint=MAIN)
    m.add(tube([(0, -0.26, 0.24), (0, 0.0, 0.15), (0, 0.24, 0.13)], [(0.14, 0.12), (0.18, 0.11), (0.13, 0.08)], 9), gray(1.45), "body", tint=MAIN)
    for x, y, z in ((0.14, 0.02, 0.46), (-0.1, 0.1, 0.45), (0.04, 0.22, 0.41), (-0.16, -0.06, 0.47), (0.1, -0.12, 0.51)):
        m.add(ball(0.035, 0.045, 0.02, 7, 4).at(x, y, z), gray(0.6), "body", tint=MAIN)
    m.add(tube([(0, -0.2, 0.34), (0, -0.3, 0.46), (0, -0.37, 0.58)], [(0.19, 0.2), (0.16, 0.165), (0.145, 0.145)], 10), c, "neck", tint=MAIN)
    m.add(ball(0.17, 0.18, 0.155, 11, 8).at(0, -0.42, 0.63), c, "head", tint=MAIN)
    m.both(ball(0.07, 0.06, 0.055, 8, 6).at(0.045, -0.57, 0.59), gray(1.5), "head", tint=MAIN)
    m.add(ball(0.032, 0.025, 0.024, 7, 5).at(0, -0.63, 0.625), DARK, "head")
    m.add(box(0.1, 0.08, 0.035, 0.012).at(0, -0.55, 0.535), gray(1.2), "jaw", tint=MAIN)
    for i in range(3):
        m.both(box(0.13, 0.006, 0.006, 0.0).rot(0, -12 + 12 * i, -16).at(0.13, -0.6, 0.585), "#efe8dc", "head")
    eyes(m, 0.115, -0.53, 0.67, 1.35)
    m.both(box(0.26, 0.17, 0.045, 0.018, top=0.9).rot(0, 24, -24).at(0.3, -0.12, 0.1), gray(0.8), "leg_FL", tint=MAIN)
    m.add(tube([(0, 0.44, 0.165), (0, 0.6, 0.12), (0, 0.68, 0.1)], [(0.12, 0.1), (0.08, 0.06), (0.07, 0.045)], 9), c, "tail", tint=MAIN)
    m.both(box(0.12, 0.26, 0.035, 0.014).rot(0, 0, 26).at(0.085, 0.78, 0.08), gray(0.8), "tail2", tint=MAIN)
    rigs.four_leg_moves(m, "bite", hop=True, heavy=1.3)
    m.export("creatures")


# ---------------------------------------------------------------- with wings


def bird():
    m = rigs.winged(Model("bird"), 0.86, (0.1, 0.0, 0.05), 0.26, tail=0.2)
    c, h = gray(1), 0.86
    m.add(tube([(0, -0.16, h + 0.06), (0, 0.0, h), (0, 0.18, h - 0.02), (0, 0.28, h + 0.0)], [(0.12, 0.13), (0.17, 0.18), (0.13, 0.13), (0.06, 0.05)], 10), c, "body", tint=MAIN)
    m.add(ball(0.13, 0.13, 0.14, 9, 7).at(0, -0.1, h - 0.03), gray(1.5), "body", tint=MAIN)
    m.add(tube([(0, -0.13, h + 0.08), (0, -0.17, h + 0.2)], [0.1, 0.09], 8), c, "head", tint=MAIN)
    m.add(ball(0.13, 0.135, 0.125, 10, 8).at(0, -0.2, h + 0.27), c, "head", tint=MAIN)
    m.add(tube([(0, -0.3, h + 0.27), (0, -0.4, h + 0.255), (0, -0.46, h + 0.21)], [(0.045, 0.042), (0.034, 0.03), (0.006, 0.006)], 7), "#e9a23c", "head")
    m.add(tube([(0, -0.3, h + 0.235), (0, -0.39, h + 0.215)], [(0.032, 0.016), (0.014, 0.008)], 6), "#c9842c", "jaw")
    for i in range(3):
        m.add(plate([(-0.02, 0), (0, 0.15), (0.02, 0)], 0.02, 0.008).rot(-46 - 20 * i).at(0, -0.17 + 0.05 * i, h + 0.37 - 0.01 * i), gray(0.62), "head", tint=MAIN)
    m.both(ball(0.018, 0.028, 0.032, 8, 6).at(0.115, -0.255, h + 0.295), DARK, "head", shade=0.0)
    m.both(ball(0.008, 0.01, 0.01, 5, 4).at(0.13, -0.265, h + 0.307), WHITE, "head", shade=0.0)

    def feathers(inner, outer, front, backs, y=0.0):
        shape = plate([(inner, front), (outer, front)] + [(outer - (outer - inner) * i / (len(backs) - 1), back) for i, back in enumerate(backs)], 0.03, 0.012, 0.9)
        return shape.bend(lambda v: (v.x, -v.z + y, h + 0.05 + v.y))
    m.both(feathers(0.1, 0.38, 0.1, (-0.17, -0.11, -0.19, -0.12, -0.2, -0.1)), gray(0.84), "wing_L", tint=MAIN)
    m.both(feathers(0.1, 0.36, 0.11, (-0.03, -0.04, -0.05)).at(0, 0, 0.02), gray(1.15), "wing_L", tint=MAIN)
    m.both(feathers(0.34, 0.7, 0.08, (-0.02, -0.06, -0.05, -0.12, -0.1, -0.17)), gray(0.62), "tip_L", tint=MAIN)
    for i in range(3):
        m.add(plate([(-0.035, 0), (-0.045, 0.24), (0, 0.29), (0.045, 0.24), (0.035, 0)], 0.02, 0.01).rot(-84, 0, (i - 1) * 17).at(0, 0.2, h + 0.0), gray(0.66 if i != 1 else 0.8), "tail", tint=MAIN)
    m.both(tube([(0.06, 0.02, h - 0.12), (0.065, 0.03, h - 0.24), (0.065, 0.02, h - 0.36)], [0.034, 0.018, 0.016], 6), "#d7902f", "leg_L")
    for turn in (-28, 0, 28):
        m.both(box(0.024, 0.12, 0.02, 0.006).rot(0, 0, turn).at(0.065 + turn * 0.0009, -0.035, h - 0.37), "#d7902f", "leg_L")
    rigs.winged_moves(m, 14, 46, stands=h - 0.385)
    m.export("creatures")


def bat():
    m = rigs.winged(Model("bat"), 1.0, (0.1, 0.0, 0.06), 0.36, tail=0.1)
    c, h = gray(1), 1.0
    m.add(ball(0.17, 0.16, 0.2, 11, 8).at(0, 0, h), c, "body", tint=MAIN)
    m.add(ball(0.11, 0.08, 0.13, 9, 6).at(0, -0.1, h - 0.03), gray(1.5), "body", tint=MAIN)
    m.add(box(0.31, 0.26, 0.26, 0.1, top=0.9, steps=3).at(0, -0.1, h + 0.24), c, "head", tint=MAIN)
    m.both(cone(0.09, 0.26, around=4).size(1, 0.45, 1).rot(0, 16).at(0.11, -0.08, h + 0.32), c, "head", tint=MAIN)
    m.both(cone(0.055, 0.17, around=4).size(1, 0.4, 1).rot(0, 16).at(0.115, -0.11, h + 0.34), "#b06a7a", "head")
    m.add(box(0.07, 0.05, 0.05, 0.016, top=0.6).at(0, -0.235, h + 0.235), "#b06a7a", "head")
    m.both(ball(0.036, 0.018, 0.04, 8, 6).at(0.085, -0.225, h + 0.285), "#ff5a3c", "head", glow=0.9)
    m.add(box(0.2, 0.15, 0.05, 0.02).at(0, -0.15, h + 0.105), gray(0.9), "jaw", tint=MAIN)
    m.both(cone(0.016, 0.07, around=5).rot(180).at(0.045, -0.225, h + 0.175), WHITE, "head")

    def skin(outline, high):
        return plate(outline, 0.022, 0.01, 0.92).bend(lambda v: (v.x, -v.z, high + v.y))
    m.both(tube([(0.1, 0, h + 0.06), (0.3, -0.07, h + 0.14), (0.47, -0.06, h + 0.06)], [0.032, 0.026, 0.024], 7), gray(0.8), "wing_L", tint=MAIN)
    m.both(skin([(0.08, 0.05), (0.3, 0.08), (0.47, 0.06), (0.45, -0.26), (0.34, -0.19), (0.24, -0.3), (0.14, -0.2), (0.07, -0.16)], h + 0.07), gray(0.55), "wing_L", tint=MAIN)
    m.both(tube([(0.46, -0.06, h + 0.06), (0.68, -0.1, h + 0.08), (0.92, 0.08, h + 0.05)], [0.024, 0.02, 0.008], 6), gray(0.8), "tip_L", tint=MAIN)
    m.both(tube([(0.46, -0.05, h + 0.06), (0.6, 0.1, h + 0.08), (0.68, 0.26, h + 0.05)], [0.02, 0.016, 0.006], 6), gray(0.8), "tip_L", tint=MAIN)
    m.both(skin([(0.45, 0.06), (0.68, 0.1), (0.92, -0.08), (0.8, -0.1), (0.68, -0.27), (0.57, -0.19), (0.45, -0.27)], h + 0.065), gray(0.5), "tip_L", tint=MAIN)
    m.both(box(0.035, 0.05, 0.1, 0.012).at(0.06, 0.02, h - 0.22), gray(0.6), "leg_L", tint=MAIN)
    rigs.winged_moves(m, 11, 46)
    m.export("creatures")


def moth():
    m = rigs.winged(Model("moth"), 1.0, (0.07, 0.0, 0.06), 0.42, tail=0.16)
    c, h = gray(1), 1.0
    fluff = "#efe3cd"
    m.add(ball(0.13, 0.15, 0.14, 10, 8).at(0, -0.02, h + 0.02), fluff, "body")
    for i in range(8):
        a = math.tau * i / 8
        m.add(cone(0.05, 0.12, around=4).rot(0, 64).rot(0, 0, math.degrees(a)).at(math.cos(a) * 0.08, math.sin(a) * 0.08 - 0.05, h + 0.08), fluff, "body")
    for i in range(4):
        r = 0.105 - 0.018 * i
        m.add(ball(r, 0.075, r, 9, 6).at(0, 0.16 + i * 0.095, h - 0.03 - 0.03 * i), c if i % 2 == 0 else gray(0.6), "tail", tint=MAIN)
    m.add(ball(0.11, 0.1, 0.1, 10, 7).at(0, -0.19, h + 0.09), c, "head", tint=MAIN)
    m.both(ball(0.05, 0.045, 0.055, 9, 7).at(0.075, -0.25, h + 0.1), "#2b1f3c", "head", glow=0.15)
    m.both(ball(0.014, 0.01, 0.016, 5, 4).at(0.09, -0.29, h + 0.125), WHITE, "head")
    for i in range(5):
        m.both(box(0.1 - 0.014 * i, 0.012, 0.012, 0.0).rot(0, 20, -10).at(0.06 + 0.032 * i, -0.26 - 0.035 * i, h + 0.23 + 0.03 * i), gray(0.7), "head", tint=MAIN)
    m.both(tube([(0.035, -0.22, h + 0.17), (0.1, -0.32, h + 0.28), (0.2, -0.42, h + 0.36)], [0.012, 0.01, 0.006], 5), gray(0.7), "head", tint=MAIN)
    flat = lambda high: (lambda v: (v.x, -v.z, high + v.y))
    m.both(plate([(0.05, 0.04), (0.28, 0.26), (0.5, 0.32), (0.5, -0.02), (0.3, -0.1), (0.06, -0.06)], 0.018, 0.008, 0.94).bend(flat(h + 0.07)), c, "wing_L", tint=MAIN)
    m.both(plate([(0.48, 0.32), (0.74, 0.34), (0.86, 0.22), (0.78, 0.04), (0.62, -0.06), (0.48, -0.02)], 0.018, 0.008, 0.94).bend(flat(h + 0.07)), gray(0.85), "tip_L", tint=MAIN)
    m.both(plate([(0.06, -0.02), (0.34, -0.04), (0.5, -0.16), (0.5, -0.34), (0.36, -0.44), (0.24, -0.36), (0.14, -0.24)], 0.018, 0.008, 0.94).bend(flat(h + 0.045)), gray(0.72), "wing_L", tint=MAIN)
    # Eyes on the wings that glow.
    for x, y, r, name in ((0.62, 0.16, 0.085, "tip_L"), (0.36, -0.25, 0.07, "wing_L")):
        for size, color, glow, up in ((1.0, gray(0.35), 0.0, 0.0), (0.66, gray(1.9), 0.8, 0.005), (0.3, gray(0.2), 0.0, 0.01)):
            m.both(turned([(r * size, 0), (r * size, 0.03), (0, 0.032)], 10).at(x, -y, h + 0.06 + up - (0.02 if name == "wing_L" else 0)), color, name, tint=MAIN, glow=glow, shade=0.0)
    for i in range(3):
        m.both(tube([(0.06, -0.1 + 0.07 * i, h - 0.08), (0.12, -0.12 + 0.08 * i, h - 0.18), (0.1, -0.1 + 0.08 * i, h - 0.27)], [0.014, 0.012, 0.007], 5), "#4b3b46", "body")
    rigs.winged_moves(m, 18, 42)
    m.export("creatures")


ALL = {"wolf": wolf, "fox": fox, "deer": deer, "goat": goat, "bull": bull, "boar": boar, "rabbit": rabbit, "rat": rat, "bear": bear, "camel": camel, "lizard": lizard, "drake": drake, "turtle": turtle, "toad": toad, "seal": seal,
       "bird": bird, "bat": bat, "moth": moth}
