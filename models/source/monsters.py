"""Everything that is neither a person nor an animal with four legs."""
import math

import rigs
from kit import KEEP, MAIN, SECOND, Model, ball, box, cone, gray, plate, ring, rock, tube, turned

DARK = "#1b1720"
WHITE = "#f4efe6"
BONE = "#e9dfc4"


def round_eyes(m, bone, x, y, z, r, color, pupil=0.45, glow=0.5, turn=0.0):
    m.both(ball(r, r * 0.7, r, 9, 7).rot(0, 0, turn).at(x, y, z), color, bone, glow=glow, shade=0.0)
    if pupil:
        m.both(ball(r * pupil, r * 0.4, r * pupil * 1.3, 7, 5).at(x + turn * 0.0006, y - r * 0.5, z), DARK, bone, shade=0.0)
        m.both(ball(r * 0.18, r * 0.14, r * 0.18, 5, 4).at(x + r * 0.22, y - r * 0.8, z + r * 0.34), WHITE, bone, shade=0.0)


def slime():
    m = rigs.blob(Model("slime"), 0.36)
    m.add(turned([(0.34, 0), (0.43, 0.03), (0.45, 0.12), (0.42, 0.27), (0.33, 0.42), (0.19, 0.52), (0.06, 0.56), (0, 0.565)], 16), gray(1), "body", tint=MAIN, glow=0.06, shade=0.34)
    # It spreads over the ground, and carries bubbles and a bone.
    for i in range(7):
        a = math.tau * i / 7 + 0.3
        r = 0.1 + 0.03 * (i % 3)
        m.add(ball(r, r, 0.055, 8, 5).at(math.cos(a) * 0.41, math.sin(a) * 0.41, 0.03), gray(0.82), "body", tint=MAIN)
    for x, y, z, r in ((0.2, -0.22, 0.42, 0.05), (-0.26, 0.1, 0.38, 0.065), (0.05, 0.2, 0.49, 0.05), (-0.3, -0.18, 0.24, 0.045), (0.34, 0.1, 0.25, 0.06), (-0.12, -0.05, 0.545, 0.04)):
        m.add(ball(r, None, None, 8, 6).at(x, y, z), gray(1.5), "body", tint=MAIN, glow=0.25)
    m.add(tube([(0, 0, 0.52), (0.02, 0.02, 0.6), (0.06, 0.04, 0.66)], [0.11, 0.055, 0.012], 8), gray(1.15), "top", tint=MAIN, glow=0.1)
    m.add(ball(0.09, 0.02, 0.05, 8, 5).rot(-30, 0, 30).at(-0.2, -0.27, 0.39), gray(2.0), "body", tint=MAIN, glow=0.3, shade=0.0)
    round_eyes(m, "body", 0.145, -0.395, 0.27, 0.075, WHITE, 0.58, 0.1, 14)
    m.add(box(0.17, 0.05, 0.05, 0.02).at(0, -0.43, 0.15), "#2b1a2e", "jaw", shade=0.0)
    for s in (-1, 1):
        m.add(cone(0.016, 0.04, around=4).rot(180).at(0.045 * s, -0.455, 0.172), WHITE, "jaw")
    rigs.blob_moves(m)
    m.export("creatures")


def walker_legs(m, feet, high, out, rise, thick, color, tint=MAIN, tip=None, fore=0.0):
    """Legs with a knee over the body. `out` says how far each one reaches, `fore` turns the feet."""
    count = len(feet)
    for i, (x, y) in enumerate(feet):
        slant = (i - (count - 1) / 2) * fore
        reach = out[i] if isinstance(out, (list, tuple)) else out
        knee = (x + reach * 0.45, y + slant * 0.5, high + rise)
        foot = (x + reach, y + slant, 0.0)
        name = "leg%d_L" % i
        m.both(tube([(x * 0.8, y, high), ((x + knee[0]) / 2, (y + knee[1]) / 2, high + rise * 0.7), knee], [thick * 1.1, thick * 1.15, thick * 0.85], 7), color, name, tint=tint)
        m.both(tube([knee, ((knee[0] + foot[0]) / 2 + 0.03, (knee[1] + foot[1]) / 2, high * 0.55 + rise * 0.3), foot], [thick * 0.86, thick * 0.7, thick * 0.18], 7), tip or color, name, tint=tint if tip is None else KEEP)
        m.both(ball(thick * 1.1, None, None, 7, 5).at(*knee), gray(1.25) if tint != KEEP else color, name, tint=tint)


def spider():
    feet = [(0.13, -0.13), (0.15, -0.05), (0.15, 0.03), (0.13, 0.1)]
    m = rigs.many_legs(Model("spider"), 0.34, feet, head=(-0.16, 0.36))
    c = gray(1)
    m.add(ball(0.19, 0.2, 0.15, 11, 7).at(0, -0.02, 0.36), c, "body", tint=MAIN)
    m.add(ball(0.27, 0.31, 0.25, 13, 9).at(0, 0.38, 0.46), gray(0.9), "rear", tint=MAIN)
    # The mark on its back.
    for s in (-1, 1):
        m.add(plate([(-0.07, 0), (0.07, 0), (0, 0.11 * s)], 0.05, 0.01).rot(-66).at(0, 0.3 + 0.03 * s, 0.69), gray(1), "rear", tint=SECOND, glow=0.45)
    for i in range(9):
        a = math.tau * i / 9
        m.add(cone(0.03, 0.14, around=4).rot(0, 58).rot(0, 0, math.degrees(a)).at(math.cos(a) * 0.2, 0.4 + math.sin(a) * 0.24, 0.56), gray(0.55), "rear", tint=MAIN)
    m.add(cone(0.05, 0.12, around=6).rot(-100).at(0, 0.66, 0.4), gray(0.6), "rear", tint=MAIN)
    m.add(box(0.27, 0.22, 0.2, 0.08, steps=2).at(0, -0.24, 0.38), gray(1.1), "head", tint=MAIN)
    m.both(ball(0.05, 0.03, 0.055, 8, 6).at(0.06, -0.345, 0.42), "#ff3b30", "head", glow=1.0, shade=0.0)
    m.both(ball(0.028, 0.02, 0.03, 7, 5).at(0.118, -0.325, 0.455), "#ff3b30", "head", glow=1.0, shade=0.0)
    m.both(ball(0.022, 0.016, 0.022, 7, 5).at(0.035, -0.335, 0.487), "#ff3b30", "head", glow=1.0, shade=0.0)
    m.both(tube([(0.06, -0.33, 0.32), (0.08, -0.39, 0.27), (0.045, -0.41, 0.19)], [0.042, 0.034, 0.006], 7), DARK, "jaw")
    m.both(tube([(0.12, -0.28, 0.33), (0.17, -0.42, 0.36), (0.15, -0.5, 0.24)], [0.026, 0.024, 0.014], 6), gray(0.8), "head", tint=MAIN)
    walker_legs(m, feet, 0.34, [0.5, 0.58, 0.58, 0.52], 0.3, 0.038, gray(0.85), fore=0.3)
    rigs.many_leg_moves(m, "bite")
    m.export("creatures")


def scorpion():
    feet = [(0.15, -0.12), (0.17, -0.01), (0.17, 0.1), (0.14, 0.2)]
    m = rigs.many_legs(Model("scorpion"), 0.22, feet, pincers=(0.14, -0.22, 0.24, 0.36, -0.44, 0.26), tail=[(0.34, 0.26), (0.54, 0.36), (0.66, 0.56), (0.62, 0.78), (0.46, 0.92)], head=(-0.2, 0.26))
    c = gray(1)
    for i, (y, wide, high) in enumerate(((-0.16, 0.34, 0.16), (-0.03, 0.4, 0.19), (0.1, 0.4, 0.19), (0.22, 0.34, 0.17), (0.32, 0.26, 0.14))):
        m.add(box(wide, 0.17, high, 0.06, top=0.8, steps=2).at(0, y, 0.25), c if i % 2 == 0 else gray(0.84), "body", tint=MAIN)
    m.add(box(0.27, 0.16, 0.14, 0.05, top=0.8, steps=2).at(0, -0.28, 0.255), gray(1.1), "head", tint=MAIN)
    m.both(ball(0.03, 0.022, 0.032, 7, 5).at(0.06, -0.345, 0.3), "#ffd23e", "head", glow=0.9, shade=0.0)
    m.both(cone(0.026, 0.1, around=5).rot(108, 0, 14).at(0.045, -0.35, 0.22), DARK, "jaw")
    at = [(0.38, 0.27), (0.54, 0.36), (0.66, 0.56), (0.62, 0.78), (0.46, 0.92)]
    for i, (y, z) in enumerate(at):
        ny, nz = at[i + 1] if i < 4 else (0.32, 0.9)
        r = 0.095 - 0.009 * i
        m.add(tube([(0, y, z), (0, (y + ny) / 2, (z + nz) / 2), (0, ny, nz)], [r * 0.72, r, r * 0.66], 8, up=(1, 0, 0)), c if i % 2 else gray(0.85), "tail%d" % i, tint=MAIN)
    m.add(ball(0.085, 0.1, 0.085, 9, 6).at(0, 0.32, 0.9), gray(1.15), "tail4", tint=MAIN)
    m.add(tube([(0, 0.27, 0.9), (0, 0.17, 0.89), (0, 0.11, 0.78)], [0.05, 0.034, 0.004], 7, up=(1, 0, 0)), DARK, "tail4")
    m.add(ball(0.022, None, None, 6, 4).at(0, 0.108, 0.78), gray(1), "tail4", tint=SECOND, glow=1.0)
    m.both(tube([(0.13, -0.22, 0.24), (0.28, -0.28, 0.29), (0.36, -0.44, 0.26)], [0.045, 0.05, 0.042], 7), gray(0.9), "arm_L", tint=MAIN)
    m.both(ball(0.115, 0.15, 0.085, 10, 7).at(0.37, -0.53, 0.26), c, "claw_L", tint=MAIN)
    m.both(tube([(0.43, -0.6, 0.26), (0.47, -0.74, 0.26), (0.38, -0.86, 0.26)], [0.055, 0.04, 0.006], 7), gray(1.1), "claw_L", tint=MAIN)
    m.both(tube([(0.3, -0.6, 0.26), (0.27, -0.72, 0.26), (0.34, -0.83, 0.26)], [0.045, 0.032, 0.006], 7), gray(0.8), "claw_L", tint=MAIN)
    walker_legs(m, feet, 0.22, [0.32, 0.38, 0.38, 0.34], 0.13, 0.03, gray(0.8), fore=0.26)
    rigs.many_leg_moves(m, "sting")
    m.export("creatures")


def crab():
    feet = [(0.28, -0.08), (0.3, 0.03), (0.27, 0.14)]
    m = rigs.many_legs(Model("crab"), 0.28, feet, pincers=(0.26, -0.18, 0.3, 0.46, -0.34, 0.34), head=(-0.16, 0.36))
    c = gray(1)
    m.add(turned([(0.2, 0), (0.35, 0.06), (0.385, 0.13), (0.34, 0.22), (0.2, 0.3), (0, 0.32)], 14).size(1.12, 0.84, 1).at(0, 0.0, 0.2), c, "body", tint=MAIN)
    m.add(turned([(0.19, 0), (0.33, 0.055), (0.36, 0.09), (0, 0.1)], 14).size(1.1, 0.83, 1).at(0, 0, 0.17), gray(1.7), "body", tint=MAIN)
    for i in range(7):
        a = math.radians(20 + i * 140 / 6)
        m.add(cone(0.045, 0.12, around=5).rot(0, 62).rot(0, 0, math.degrees(a)).at(math.cos(a) * 0.37, math.sin(a) * 0.27, 0.35), gray(0.7), "body", tint=MAIN)
    for x, y, r in ((0.12, 0.05, 0.05), (-0.15, 0.08, 0.06), (0.02, 0.17, 0.045), (-0.05, -0.08, 0.04)):
        m.add(ball(r, r, r * 0.55, 7, 5).at(x, y, 0.5), gray(0.72), "body", tint=MAIN)
    m.both(tube([(0.09, -0.24, 0.38), (0.1, -0.27, 0.48), (0.11, -0.28, 0.55)], [0.032, 0.026, 0.026], 7), gray(0.85), "head", tint=MAIN)
    round_eyes(m, "head", 0.11, -0.285, 0.585, 0.058, WHITE, 0.55, 0.1)
    m.add(box(0.15, 0.04, 0.04, 0.015).at(0, -0.315, 0.3), "#3d1c20", "jaw", shade=0.0)
    m.both(tube([(0.24, -0.16, 0.3), (0.4, -0.2, 0.36), (0.46, -0.34, 0.34)], [0.055, 0.06, 0.05], 7), gray(0.9), "arm_L", tint=MAIN)
    # One claw is far bigger than the other.
    for s, k in ((1, 1.0), (-1, 1.45)):
        bone = "claw_L" if s > 0 else "claw_R"
        at = lambda shape: shape.size(k).at(0.46 * s, -0.34, 0.34)
        m.add(at(ball(0.115, 0.14, 0.12, 10, 7).at(0.0, -0.08, 0.02)), c, bone, tint=MAIN)
        m.add(at(tube([(0.0, -0.17, 0.07), (0.01 * s, -0.3, 0.12), (-0.02 * s, -0.38, 0.06)], [0.062, 0.048, 0.006], 7)), gray(1.12), bone, tint=MAIN)
        m.add(at(tube([(0.0, -0.17, -0.02), (0.0, -0.27, -0.04), (-0.01 * s, -0.35, 0.02)], [0.046, 0.034, 0.006], 7)), gray(1.6), bone, tint=MAIN)
    walker_legs(m, feet, 0.28, [0.34, 0.38, 0.34], 0.13, 0.042, gray(0.86), fore=0.34)
    rigs.many_leg_moves(m, "bite")
    m.export("creatures")


def beetle():
    feet = [(0.18, -0.12), (0.21, 0.04), (0.19, 0.2)]
    m = rigs.many_legs(Model("beetle"), 0.26, feet, head=(-0.24, 0.3))
    c = gray(1)
    m.add(ball(0.26, 0.36, 0.14, 12, 7).at(0, 0.08, 0.25), DARK, "body")
    m.add(ball(0.24, 0.17, 0.19, 12, 7).at(0, -0.14, 0.34), gray(0.72), "body", tint=MAIN, metal=0.7)
    # Two hard wings with a line between them.
    half = ball(0.3, 0.36, 0.29, 14, 9).bend(lambda v: (max(v.x, 0.006), v.y, max(v.z, -0.06)))
    m.both(half.at(0, 0.14, 0.32), c, "rear", tint=MAIN, metal=0.8)
    for y, r in ((0.02, 0.05), (0.2, 0.065), (0.34, 0.04)):
        m.both(ball(r, r, 0.03, 8, 5).rot(0, 34).at(0.17, y, 0.545 - abs(y - 0.14) * 0.26), gray(1), "rear", tint=SECOND, glow=0.35)
    m.add(box(0.24, 0.17, 0.17, 0.06, top=0.85, steps=2).at(0, -0.32, 0.33), gray(0.6), "head", tint=MAIN, metal=0.7)
    m.both(ball(0.035, 0.03, 0.04, 8, 6).at(0.11, -0.37, 0.36), "#ffc23d", "head", glow=0.8, shade=0.0)
    # The horn, with a fork at its end.
    m.add(tube([(0, -0.38, 0.38), (0, -0.56, 0.46), (0, -0.66, 0.62)], [0.06, 0.044, 0.03], 8, up=(1, 0, 0)), gray(0.5), "head", tint=MAIN, metal=0.8)
    m.both(tube([(0, -0.655, 0.6), (0.05, -0.68, 0.68), (0.1, -0.66, 0.74)], [0.03, 0.024, 0.005], 6), gray(0.5), "head", tint=MAIN, metal=0.8)
    m.both(tube([(0.07, -0.39, 0.26), (0.11, -0.5, 0.24), (0.04, -0.57, 0.24)], [0.032, 0.028, 0.005], 6), DARK, "jaw")
    m.both(tube([(0.08, -0.36, 0.41), (0.2, -0.46, 0.5), (0.27, -0.5, 0.48)], [0.012, 0.01, 0.018], 5), DARK, "head")
    walker_legs(m, feet, 0.26, [0.32, 0.36, 0.34], 0.1, 0.036, "#2b2530", KEEP, fore=0.32)
    rigs.many_leg_moves(m, "bite")
    m.export("creatures")


# ---------------------------------------------------------------- floating


def ghost():
    m = rigs.floating(Model("ghost"), 0.9, (0.24, 0.1), 3, 0.2, 0.06)
    c, g = gray(1), dict(tint=MAIN, glow=0.22)
    m.add(tube([(0, 0.02, 0.78), (0, 0, 0.94), (0, -0.01, 1.1)], [(0.25, 0.2), (0.24, 0.19), (0.17, 0.15)], 12), c, "body", **g)
    # A hood with an empty face.
    m.add(ball(0.25, 0.245, 0.27, 13, 9).at(0, -0.01, 1.28), c, "head", **g)
    m.add(ball(0.18, 0.1, 0.2, 11, 8).at(0, -0.175, 1.25), "#150f24", "head", shade=0.0)
    m.add(tube([(0, 0.1, 1.45), (0, 0.22, 1.5), (0, 0.33, 1.42)], [0.13, 0.08, 0.02], 8), gray(0.9), "head", **g)
    m.both(ball(0.042, 0.02, 0.056, 8, 6).rot(0, -14).at(0.075, -0.262, 1.29), "#dffcff", "head", glow=1.0, shade=0.0)
    m.add(ball(0.045, 0.02, 0.06, 8, 6).at(0, -0.262, 1.16), "#8fd8e8", "jaw", glow=0.6, shade=0.0)
    m.both(tube([(0.22, 0, 1.02), (0.26, 0, 0.9), (0.264, 0, 0.79)], [0.075, 0.07, 0.07], 8), c, "arm_L", **g)
    m.both(tube([(0.264, 0, 0.81), (0.268, 0, 0.7), (0.27, 0.01, 0.6)], [0.068, 0.088, 0.115], 9, ends=False), gray(0.94), "fore_L", **g)
    m.both(box(0.07, 0.08, 0.08, 0.025).at(0.27, -0.01, 0.6), gray(1.4), "hand_L", **g)
    for i in range(3):
        m.both(cone(0.014, 0.08, around=5).rot(180).at(0.246 + 0.024 * i, -0.02, 0.57), gray(1.5), "hand_L", **g)
    sizes = ((0.255, 0.205), (0.24, 0.19), (0.17, 0.135), (0.06, 0.05))
    for i in range(3):
        y, z = 0.06 * (i + 1), 0.84 - 0.2 * i
        m.add(tube([(0, y - 0.03, z + 0.03), (0, y + 0.02, z - 0.1), (0, y + 0.06, z - 0.23)], [sizes[i], tuple((a + b) / 2 for a, b in zip(sizes[i], sizes[i + 1])), sizes[i + 1]], 12, ends=i == 2), gray(0.92 - 0.12 * i), "trail%d" % i, tint=MAIN, glow=0.22 + 0.1 * i)
    for i in range(6):
        a = math.tau * i / 6
        m.add(cone(0.07, 0.24, around=4).rot(180).at(math.cos(a) * 0.15, 0.17 + math.sin(a) * 0.12, 0.45), gray(0.8), "trail1", tint=MAIN, glow=0.35)
    # A broken chain.
    for i in range(4):
        m.add(ring(0.035, 0.011, 8, 5).rot(90 if i % 2 else 0, 90).at(-0.27, -0.01, 0.58 - 0.055 * i), "#6d7480", "hand_R", metal=1.0)
    rigs.floating_moves(m)
    m.export("creatures")


def wisp():
    m = rigs.floating(Model("wisp"), 0.8, (0.22, 0.06), 3, 0.16, 0.05)
    c = gray(1)
    m.add(ball(0.17, 0.17, 0.18, 12, 9).at(0, 0, 0.86), gray(2.2), "body", tint=MAIN, glow=1.0, shade=0.0)
    m.add(tube([(0, 0.02, 0.66), (0, 0.03, 0.8), (0, 0.06, 1.0), (0, 0.1, 1.16), (0, 0.06, 1.3)], [(0.1, 0.09), (0.225, 0.17), (0.2, 0.15), (0.1, 0.08), (0.012, 0.012)], 10), c, "body", tint=MAIN, glow=0.75, shade=0.0)
    for s, h, y in ((1, 0.24, 0.05), (-1, 0.3, 0.07)):
        m.add(tube([(0.14 * s, y, 0.92), (0.2 * s, y + 0.02, 1.04), (0.17 * s, y + 0.02, 0.92 + h)], [0.07, 0.05, 0.008], 7), gray(0.9), "head", tint=MAIN, glow=0.75, shade=0.0)
    m.both(ball(0.036, 0.02, 0.056, 8, 6).at(0.065, -0.168, 0.88), DARK, "body", shade=0.0)
    m.add(ball(0.03, 0.016, 0.024, 8, 5).at(0, -0.172, 0.79), DARK, "body", shade=0.0)
    for i in range(3):
        y, z, r = 0.05 * (i + 1), 0.74 - 0.16 * i, 0.13 - 0.04 * i
        m.add(tube([(0, y - 0.02, z + 0.04), (0, y + 0.02, z - 0.07), (0, y + 0.05, z - 0.2)], [r, r * 0.85, max(r - 0.05, 0.006)], 8), gray(0.9 - 0.16 * i), "trail%d" % i, tint=MAIN, glow=0.7, shade=0.0)
    # Sparks that circle it, one on each arm.
    m.both(rock(0.05, 0.05, 0.065, 0.0).at(0.264, -0.02, 0.5), gray(1.6), "hand_L", tint=MAIN, glow=1.0, shade=0.0)
    m.both(rock(0.032, 0.032, 0.045, 0.0).at(0.25, 0.02, 0.68), gray(1.3), "fore_L", tint=MAIN, glow=1.0, shade=0.0)
    rigs.floating_moves(m, (-60, -30))
    m.export("creatures")


def void():
    """An eye in a shell of stone that holds the night."""
    m = rigs.floating(Model("void"), 0.95, (0.34, 0.0), 3, 0.2, 0.05)
    c = gray(1)
    night = "#140d22"
    m.add(ball(0.29, 0.28, 0.29, 14, 10).at(0, 0, 0.98), night, "body", shade=0.0)
    m.add(ball(0.19, 0.08, 0.19, 14, 8).at(0, -0.225, 0.98), gray(1.7), "body", tint=MAIN, glow=0.7, shade=0.0)
    m.add(ball(0.125, 0.05, 0.125, 12, 7).at(0, -0.275, 0.98), gray(0.9), "body", tint=MAIN, glow=1.0, shade=0.0)
    m.add(ball(0.035, 0.03, 0.1, 8, 7).at(0, -0.31, 0.98), night, "body", shade=0.0)
    m.add(ball(0.022, 0.015, 0.022, 6, 4).at(0.05, -0.325, 1.03), WHITE, "body", glow=1.0, shade=0.0)
    # Lids and a crown of broken plates.
    for s, z, t in ((1, 1.13, -24), (-1, 0.83, 24)):
        m.add(box(0.42, 0.2, 0.1, 0.035, top=0.8 if s > 0 else 1.2).rough(0.012, 3).rot(t).at(0, -0.2, z), gray(0.62), "head" if s > 0 else "jaw", tint=MAIN, smooth=20.0)
    for i in range(7):
        a = math.radians(-20 + i * 220 / 6)
        m.add(cone(0.075, 0.26 + 0.07 * (i % 2), around=4).rot(0, 90 - math.degrees(a)).at(math.cos(a) * 0.24, 0.05, 1.0 + math.sin(a) * 0.24), gray(0.55 if i % 2 else 0.75), "body", tint=MAIN, smooth=20.0)
    for i in range(5):
        a = math.tau * i / 5
        m.add(rock(0.11, 0.1, 0.1, 0.1, i + 1).at(math.cos(a) * 0.19, 0.17, 0.98 + math.sin(a) * 0.19), gray(0.5), "body", tint=MAIN, smooth=20.0)
    # Hands of stone that hang in the air.
    m.both(rock(0.07, 0.07, 0.11, 0.1, 4).at(0.4, 0, 0.8), gray(0.7), "arm_L", tint=MAIN, smooth=20.0)
    m.both(ball(0.035, None, None, 7, 5).at(0.4, 0, 0.67), gray(1.4), "fore_L", tint=MAIN, glow=1.0, shade=0.0)
    m.both(box(0.12, 0.1, 0.13, 0.03).rough(0.01, 6).at(0.4, 0, 0.55), gray(0.7), "hand_L", tint=MAIN, smooth=20.0)
    for i in range(3):
        m.both(cone(0.028, 0.15, around=4).rot(180, (i - 1) * 12).at(0.36 + 0.04 * i, -0.01, 0.5), gray(0.9), "hand_L", tint=MAIN, smooth=20.0)
    for i in range(3):
        y, z = 0.05 * (i + 1), 0.89 - 0.2 * i
        for k in range(4 - i):
            a = math.tau * k / (4 - i) + i * 0.6
            r = 0.15 - 0.045 * i
            m.add(tube([(math.cos(a) * r, y + math.sin(a) * r, z - 0.04), (math.cos(a) * r * 1.1, y + math.sin(a) * r + 0.02, z - 0.17), (math.cos(a) * r * 0.6, y + math.sin(a) * r * 0.6 + 0.05, z - 0.32)], [0.055 - 0.01 * i, 0.04 - 0.008 * i, 0.006], 6), night if k % 2 else gray(0.5), "trail%d" % i, tint=KEEP if k % 2 else MAIN, glow=0.0 if k % 2 else 0.3)
    rigs.floating_moves(m, (-20, -20))
    m.export("creatures")


def siren():
    """Half a singer, half a bird or a fish: arms with long feathers and a tail with a fan."""
    m = rigs.floating(Model("siren"), 0.86, (0.2, 0.14), 3, 0.2, 0.08)
    c = gray(1)
    skin, hair = "#e9c9b0", gray(0.5)
    m.add(tube([(0, 0.02, 0.74), (0, 0, 0.86), (0, -0.01, 1.0), (0, 0, 1.08)], [(0.15, 0.13), (0.125, 0.1), (0.16, 0.115), (0.07, 0.06)], 11), skin, "body")
    m.add(box(0.33, 0.25, 0.12, 0.05, steps=2).at(0, -0.01, 0.97), gray(0.85), "body", tint=MAIN)
    m.add(ring(0.085, 0.022, 10, 5).at(0, -0.005, 1.07), "#e2ae45", "body", metal=1.0)
    m.add(ball(0.026, 0.02, 0.034, 7, 5).at(0, -0.1, 1.04), gray(1), "body", tint=SECOND, glow=0.9)
    m.add(box(0.37, 0.34, 0.36, 0.13, steps=3).at(0, -0.01, 1.28), skin, "head")
    m.both(ball(0.034, 0.018, 0.052, 8, 6).at(0.088, -0.178, 1.28), gray(1.5), "head", tint=MAIN, glow=0.9, shade=0.0)
    m.add(ball(0.036, 0.014, 0.026, 8, 5).at(0, -0.18, 1.175), "#8e2f46", "jaw", shade=0.0)
    m.add(box(0.41, 0.38, 0.17, 0.08, top=0.8, steps=2).at(0, 0.015, 1.43), hair, "head", tint=MAIN)
    m.add(tube([(0, 0.12, 1.4), (0, 0.19, 1.2), (0, 0.2, 1.0), (0, 0.24, 0.8)], [(0.2, 0.09), (0.2, 0.08), (0.17, 0.06), (0.05, 0.02)], 10), hair, "head", tint=MAIN)
    m.both(tube([(0.18, -0.04, 1.42), (0.215, -0.07, 1.24), (0.17, -0.08, 1.06)], [0.06, 0.055, 0.012], 7), hair, "head", tint=MAIN)
    for i in range(3):
        m.both(plate([(-0.025, 0), (-0.035, 0.16), (0, 0.24), (0.035, 0.16), (0.025, 0)], 0.02, 0.008).rot(-30 - 10 * i, 26 + 24 * i).at(0.08 + 0.045 * i, 0.05 + 0.02 * i, 1.46 - 0.05 * i), gray(1.2 - 0.14 * i), "head", tint=MAIN)
    m.both(tube([(0.18, 0, 1.01), (0.215, 0, 0.9), (0.22, 0, 0.8)], [0.052, 0.046, 0.042], 7), skin, "arm_L")
    m.both(tube([(0.22, 0, 0.81), (0.224, 0, 0.64)], [0.042, 0.036], 7), skin, "fore_L")
    m.both(box(0.06, 0.075, 0.08, 0.022).at(0.225, -0.01, 0.61), skin, "hand_L")
    for bone, x, top, count, size in (("arm_L", 0.215, 0.98, 4, 0.9), ("fore_L", 0.222, 0.8, 5, 1.1)):
        for i in range(count):
            m.both(plate([(-0.032, 0), (-0.045, 0.22 * size), (0, 0.32 * size), (0.045, 0.22 * size), (0.032, 0)], 0.018, 0.008).rot(-118 - 6 * i, 0, 0).rot(0, 0, 12).at(x, 0.02, top - 0.042 * i), gray((0.7, 0.95, 1.2, 0.85, 1.05)[i]), bone, tint=MAIN)
    sizes = ((0.17, 0.14), (0.15, 0.125), (0.095, 0.08), (0.05, 0.035))
    for i in range(3):
        y, z = 0.08 * (i + 1), 0.8 - 0.2 * i
        m.add(tube([(0, y - 0.05, z + 0.04), (0, y + 0.02, z - 0.1), (0, y + 0.07, z - 0.22)], [sizes[i], tuple((a + b) / 2 for a, b in zip(sizes[i], sizes[i + 1])), sizes[i + 1]], 10), gray(1 - 0.1 * i), "trail%d" % i, tint=MAIN)
        m.add(ring(sizes[i][0] * 0.98, 0.016, 12, 5).size(1, 0.84, 1).at(0, y - 0.035, z), gray(1.5), "trail%d" % i, tint=MAIN)
    for i in range(5):
        m.add(plate([(-0.03, 0), (-0.055, 0.2), (0, 0.3), (0.055, 0.2), (0.03, 0)], 0.016, 0.007).rot(-132, 0, (i - 2) * 26).at(0, 0.3, 0.2), gray(0.8 + 0.15 * (i % 2)), "trail2", tint=MAIN)
    rigs.floating_moves(m, (-26, -40))
    m.export("creatures")


# ---------------------------------------------------------------- without legs


def eel():
    links, high, length = 5, 0.17, 1.9
    m = rigs.chain(Model("eel"), links, high, -0.6, length)
    c = gray(1)
    ys = [0.06 + length * 0.55 * i / links for i in range(links + 1)]
    radii = [0.165, 0.155, 0.135, 0.105, 0.07, 0.03]
    m.add(tube([(0, -0.28, high + 0.005), (0, -0.1, high), (0, 0.1, high)], [0.15, 0.168, 0.165], 10), c, "body", tint=MAIN)
    m.add(tube([(0, -0.5, high + 0.01), (0, -0.36, high + 0.01), (0, -0.22, high)], [0.135, 0.145, 0.155], 10), c, "front", tint=MAIN)
    for i in range(links):
        m.add(ball(radii[i] * 0.99, None, None, 10, 7).at(0, ys[i], high), c, "link%d" % i, tint=MAIN)
        m.add(tube([(0, ys[i], high), (0, (ys[i] + ys[i + 1]) / 2, high), (0, ys[i + 1] + 0.02, high)], [radii[i], (radii[i] + radii[i + 1]) / 2, radii[i + 1]], 10), c, "link%d" % i, tint=MAIN)
    # Lights along the side and a fin along the back.
    for i in range(links):
        y = (ys[i] + ys[i + 1]) / 2
        r = (radii[i] + radii[i + 1]) / 2
        m.both(ball(0.02, 0.035, 0.022, 7, 5).at(r * 0.97, y, high + 0.02), gray(1.2), "link%d" % i, tint=SECOND, glow=1.0, shade=0.0)
        m.add(plate([(-0.1, 0), (-0.06, 0.1), (0.03, 0.13), (0.1, 0.02)], 0.02, 0.008).rot(0, 0, 90).at(0, y, high + r * 0.85), gray(0.6), "link%d" % i, tint=MAIN)
    for y in (-0.36, -0.2, -0.05):
        m.add(plate([(-0.09, 0), (-0.05, 0.13), (0.03, 0.17), (0.09, 0.02)], 0.022, 0.008).rot(0, 0, 90).at(0, y, high + 0.13), gray(0.6), "front" if y < -0.15 else "body", tint=MAIN)
    m.add(plate([(-0.02, 0), (-0.14, 0.14), (-0.07, 0.26), (0.0, 0.17), (0.07, 0.26), (0.14, 0.14), (0.02, 0)], 0.018, 0.008).rot(-90, 90).at(0, ys[-1] - 0.03, high), gray(0.65), "link4", tint=MAIN)
    m.add(tube([(0, -0.46, high + 0.03), (0, -0.6, high + 0.045), (0, -0.78, high + 0.03), (0, -0.88, high + 0.015)], [(0.14, 0.11), (0.17, 0.12), (0.12, 0.075), (0.065, 0.042)], 10), c, "head", tint=MAIN)
    m.add(tube([(0, -0.5, high - 0.06), (0, -0.7, high - 0.07), (0, -0.85, high - 0.05)], [(0.125, 0.05), (0.115, 0.04), (0.055, 0.025)], 9), gray(1.5), "jaw", tint=MAIN)
    for i in range(4):
        m.both(cone(0.015, 0.065, around=4).rot(180).at(0.118 - 0.018 * i, -0.67 - 0.055 * i, high + 0.0), WHITE, "head")
        m.both(cone(0.012, 0.05, around=4).at(0.1 - 0.016 * i, -0.68 - 0.05 * i, high - 0.05), WHITE, "jaw")
    m.both(ball(0.035, 0.045, 0.045, 8, 6).at(0.13, -0.63, high + 0.11), gray(1.4), "head", tint=SECOND, glow=0.9, shade=0.0)
    m.both(box(0.02, 0.014, 0.06, 0.004).at(0.158, -0.642, high + 0.11), DARK, "head", shade=0.0)
    m.both(plate([(0, -0.05), (0.15, -0.09), (0.22, 0.0), (0.15, 0.1), (0, 0.07)], 0.02, 0.008).rot(0, 0, 50).at(0.13, -0.5, high + 0.03), gray(0.6), "head", tint=MAIN)
    rigs.chain_moves(m)
    m.export("creatures")


def plant():
    m = rigs.rooted(Model("plant"))
    c = gray(1)
    stalk, leaf = gray(0.72), gray(0.95)
    m.add(ball(0.2, 0.2, 0.14, 11, 7).at(0, 0, 0.1), gray(0.6), "body", tint=MAIN)
    for i in range(6):
        a = math.degrees(math.tau * i / 6)
        m.add(tube([(0.12, 0, 0.1), (0.28, 0.02, 0.07), (0.42, -0.02, 0.0)], [0.045, 0.034, 0.006], 6).rot(0, 0, a + 18), "#6b4a31", "body")
        m.add(plate([(-0.02, 0), (-0.09, 0.14), (-0.06, 0.28), (0, 0.38), (0.06, 0.28), (0.09, 0.14), (0.02, 0)], 0.025, 0.01).rot(64 if i % 2 else 50).rot(0, 0, a).at(0, 0, 0.12), leaf if i % 2 else gray(0.78), "body", tint=MAIN, sway=0.05)
    m.add(tube([(0, 0, 0.1), (0, 0.04, 0.26), (0, 0.02, 0.43)], [0.11, 0.085, 0.075], 9), stalk, "stem", tint=MAIN)
    m.add(tube([(0, 0.02, 0.4), (0, 0.02, 0.6), (0, -0.05, 0.8)], [0.076, 0.068, 0.07], 9), stalk, "stem2", tint=MAIN)
    for bone, y, z, s in (("stem", 0.1, 0.28, 1), ("stem", -0.07, 0.34, -1), ("stem2", 0.08, 0.52, 1), ("stem2", 0.06, 0.66, 1)):
        m.add(cone(0.026, 0.11, around=5).rot(-74 * s).at(0, y, z), BONE, bone)
    # The head: two halves full of teeth, ringed with petals.
    for i in range(8):
        a = 360 * i / 8 + 22
        m.add(plate([(-0.05, 0), (-0.095, 0.14), (0, 0.29), (0.095, 0.14), (0.05, 0)], 0.022, 0.008).rot(12, a).at(0, 0.03, 0.86).bend(lambda v: (v.x, v.y, v.z)), gray(1) if i % 2 else gray(0.75), "head", tint=SECOND)
    m.add(ball(0.23, 0.27, 0.17, 12, 8).bend(lambda v: (v.x, v.y, max(v.z, -0.02))).at(0, -0.15, 0.9), c, "head", tint=MAIN)
    m.add(ball(0.2, 0.23, 0.03, 11, 6).at(0, -0.15, 0.875), "#8c2a3d", "head", shade=0.0)
    m.add(ball(0.22, 0.26, 0.14, 12, 8).bend(lambda v: (v.x, v.y, min(v.z, 0.02))).at(0, -0.14, 0.83), gray(1.2), "jaw", tint=MAIN)
    m.add(ball(0.19, 0.22, 0.03, 11, 6).at(0, -0.14, 0.845), "#a83a4e", "jaw", shade=0.0)
    for i in range(7):
        a = math.radians(200 + 140 * i / 6)
        x, y = math.cos(a) * 0.2, -0.15 + math.sin(a) * 0.235
        m.add(cone(0.024, 0.1, around=4).rot(180).at(x, y, 0.895), WHITE, "head")
        if i < 6:
            b = math.radians(212 + 140 * i / 6)
            m.add(cone(0.022, 0.085, around=4).at(math.cos(b) * 0.185, -0.14 + math.sin(b) * 0.22, 0.83), WHITE, "jaw")
    m.both(ball(0.045, 0.035, 0.035, 8, 6).at(0.11, -0.29, 1.0), "#ffdd55", "head", glow=0.8, shade=0.0)
    for x, y, r in ((0.05, -0.08, 0.035), (-0.08, -0.03, 0.045), (0.0, 0.04, 0.03)):
        m.add(ball(r, r, r * 0.6, 7, 5).at(x, y, 1.055), gray(1.5), "head", tint=MAIN)
    m.both(tube([(0.07, 0, 0.34), (0.26, 0.0, 0.42), (0.53, 0, 0.36)], [0.05, 0.042, 0.036], 7), stalk, "arm_L", tint=MAIN)
    m.both(tube([(0.52, 0, 0.36), (0.68, 0, 0.42), (0.84, 0, 0.5)], [0.037, 0.03, 0.02], 7), stalk, "fore_L", tint=MAIN)
    for x, z in ((0.24, 0.46), (0.42, 0.43)):
        m.both(cone(0.02, 0.085, around=5).rot(0, 14).at(x, 0, z), BONE, "arm_L")
    m.both(plate([(0, -0.03), (0.1, -0.11), (0.26, -0.06), (0.36, 0.02), (0.24, 0.1), (0.1, 0.1), (0, 0.03)], 0.03, 0.012).rot(-40, -30).at(0.8, 0, 0.48), leaf, "fore_L", tint=MAIN)
    rigs.rooted_moves(m)
    m.export("creatures")


def sporeling():
    m = rigs.two_legs(Model("sporeling"), hip=0.2, chest=0.32, neck=0.5, shoulder=(0.19, 0.44), elbow=0.33, hand=0.21, leg=0.09, knee=0.12, ankle=0.05)
    c, stem = gray(1), "#efe2c6"
    m.add(turned([(0.15, 0), (0.2, 0.05), (0.21, 0.14), (0.185, 0.26), (0.17, 0.4), (0.15, 0.46)], 12).at(0, 0, 0.16), stem, "chest")
    m.add(ball(0.19, 0.19, 0.1, 11, 6).at(0, 0, 0.19), "#dccaa5", "hips")
    # A cap with spots, gills under it.
    m.add(turned([(0.14, 0.02), (0.34, 0.0), (0.385, 0.05), (0.37, 0.14), (0.3, 0.27), (0.17, 0.36), (0.05, 0.395), (0, 0.4)], 16).rot(-16).at(0, 0.06, 0.6), c, "head", tint=MAIN)
    m.add(turned([(0.12, 0.05), (0.33, 0.012), (0.34, 0.0), (0.13, 0.0)], 16).rot(-16).at(0, 0.06, 0.59), "#cdb58c", "head")
    for i, (a, up, r) in enumerate(((-100, 0.16, 0.08), (-35, 0.2, 0.06), (30, 0.13, 0.085), (95, 0.2, 0.07), (150, 0.14, 0.075), (215, 0.21, 0.055), (-65, 0.31, 0.05), (120, 0.33, 0.06), (0, 0.33, 0.04))):
        far = 0.365 * math.sqrt(max(1 - (up / 0.41) ** 2, 0))
        m.add(ball(r, r, r * 0.5, 9, 5).rot(0, math.degrees(math.atan2(far, up + 0.06)), a).at(math.cos(math.radians(a)) * far, math.sin(math.radians(a)) * far, up + 0.01).rot(-16).at(0, 0.06, 0.6), gray(1.9), "head", tint=SECOND, glow=0.35)
    m.both(ball(0.03, 0.018, 0.05, 8, 6).at(0.075, -0.175, 0.46), DARK, "head", shade=0.0)
    m.both(ball(0.01, 0.008, 0.014, 5, 4).at(0.085, -0.192, 0.478), WHITE, "head", shade=0.0)
    m.add(box(0.07, 0.02, 0.02, 0.006).at(0, -0.19, 0.365), "#7d4a3c", "jaw", shade=0.0)
    m.both(ball(0.03, 0.012, 0.018, 7, 4).at(0.12, -0.165, 0.39), "#e9a28c", "head")
    m.both(tube([(0.17, 0, 0.45), (0.205, 0, 0.33)], [0.048, 0.042], 7), stem, "arm_L")
    m.both(tube([(0.205, 0, 0.34), (0.212, 0, 0.22)], [0.042, 0.05], 7), stem, "fore_L")
    m.both(ball(0.05, None, None, 7, 5).at(0.212, 0, 0.2), stem, "hand_L")
    m.both(tube([(0.09, 0, 0.2), (0.09, 0, 0.11)], [0.07, 0.06], 8), stem, "leg_L")
    m.both(tube([(0.09, 0, 0.12), (0.09, 0, 0.05)], [0.06, 0.06], 8), stem, "shin_L")
    m.both(box(0.13, 0.19, 0.07, 0.028, top=0.8).at(0.09, -0.03, 0.037), "#b99c6b", "foot_L")
    # A little one grows on its cap.
    m.add(tube([(0.2, 0.1, 0.82), (0.24, 0.12, 0.95)], [0.028, 0.022], 6), stem, "head")
    m.add(turned([(0.0, 0), (0.085, 0.0), (0.075, 0.045), (0.03, 0.085), (0, 0.09)], 10).rot(0, 12).at(0.24, 0.12, 0.94), gray(1.1), "head", tint=MAIN)
    rigs.creature_people(m, "smash", heavy=0.85)
    m.export("creatures")


ALL = {"slime": slime, "spider": spider, "scorpion": scorpion, "crab": crab, "beetle": beetle, "ghost": ghost, "wisp": wisp, "void": void, "siren": siren, "eel": eel, "plant": plant, "sporeling": sporeling}
