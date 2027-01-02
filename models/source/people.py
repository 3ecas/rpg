"""The hero, everybody in the villages, and the creatures on two legs."""
import rigs
from kit import BOOTS, HAIR, HANDS, KEEP, LEGS, MAIN, SECOND, SKIN, Model, ball, blade, box, cone, gray, plate, ring, rock, tube, turned

DARK = "#1b1720"
WHITE = "#f4efe6"
STEEL = "#b9c0cc"
IRON = "#6d7480"
WOOD = "#7a5230"
LEATHER = "#6b4528"
GOLD = "#e2ae45"
BONE = "#e6dcc0"


def face(m, z=1.2, y=-0.215, wide=0.105, size=1.0, color=DARK, glow=0.0, brows=None, white=True):
    m.both(ball(0.036 * size, 0.018, 0.055 * size, 8, 6).at(wide, y, z), color, "head", glow=glow, shade=0.0)
    if white:
        m.both(ball(0.012 * size, 0.008, 0.016 * size, 6, 4).at(wide + 0.012, y - 0.016, z + 0.024 * size), WHITE, "head", shade=0.0)
    if brows is not None:
        m.both(box(0.1 * size, 0.03, 0.026, 0.01).rot(0, 6).at(wide, y - 0.006, z + 0.085 * size), brows[0], "head", tint=brows[1], shade=0.0)


def limbs(m, arm, leg, thick_arm=0.075, thick_leg=0.085, arm_tint=MAIN, leg_tint=LEGS, shoulder=(0.27, 0.9), elbow=0.7, hand=0.5, leg_x=0.12, hip=0.5, knee=0.29, ankle=0.09, arm_piece=None, leg_piece=None):
    """Sleeves and trousers."""
    x = shoulder[0]
    if arm_piece:
        m.use(arm_piece)
    m.both(tube([(x - 0.02, 0, shoulder[1] + 0.02), (x * 1.06, 0, (shoulder[1] + elbow) / 2), (x * 1.1, 0, elbow)], [thick_arm * 1.12, thick_arm, thick_arm * 0.95], 8), arm, "arm_L", tint=arm_tint)
    m.both(tube([(x * 1.1, 0, elbow + 0.01), (x * 1.12, 0, hand + 0.06)], [thick_arm * 0.94, thick_arm * 0.9], 8), arm, "fore_L", tint=arm_tint)
    if leg_piece:
        m.use(leg_piece)
    m.both(tube([(leg_x, 0, hip + 0.02), (leg_x, 0, knee)], [thick_leg * 1.12, thick_leg], 8), leg, "leg_L", tint=leg_tint)
    m.both(tube([(leg_x, 0, knee + 0.01), (leg_x, 0, ankle + 0.02)], [thick_leg * 0.98, thick_leg * 0.86], 8), leg, "shin_L", tint=leg_tint)


def human():
    m = rigs.two_legs(Model("human"))
    rigs.hero_moves(m)
    # Bare: head, neck and hands.
    m.use("skin")
    m.add(box(0.46, 0.42, 0.44, 0.15, steps=3).at(0, -0.01, 1.2), gray(1), "head", tint=SKIN, shade=0.16)
    m.add(tube([(0, 0.01, 0.9), (0, 0, 1.03)], [0.085, 0.08], 8), gray(0.86), "head", tint=SKIN)
    m.both(ball(0.035, 0.05, 0.065, 8, 6).at(0.235, 0.01, 1.19), gray(0.94), "head", tint=SKIN)
    m.add(box(0.05, 0.05, 0.055, 0.02).at(0, -0.225, 1.155), gray(0.95), "head", tint=SKIN)
    m.add(box(0.1, 0.012, 0.016, 0.005).at(0, -0.213, 1.085), "#8c4a3c", "head")
    face(m)
    m.both(box(0.085, 0.11, 0.1, 0.03, steps=2).at(0.302, -0.005, 0.505), gray(0.98), "hand_L", tint=SKIN)
    m.both(box(0.035, 0.045, 0.065, 0.015).at(0.262, -0.055, 0.52), gray(0.95), "hand_L", tint=SKIN)
    # Simple clothes.
    m.use("shirt")
    m.add(box(0.4, 0.27, 0.27, 0.09, top=1.08, steps=2).at(0, 0, 0.83), gray(1), "chest", tint=MAIN)
    m.add(box(0.37, 0.26, 0.24, 0.08, top=0.96, steps=2).at(0, 0, 0.62), gray(0.94), "hips", tint=MAIN)
    m.add(box(0.4, 0.29, 0.13, 0.05, top=0.92).at(0, 0, 0.5), gray(0.86), "hips", tint=MAIN)
    m.add(turned([(0.1, 0), (0.125, 0.02), (0.11, 0.06), (0.085, 0.07)], 10).at(0, 0, 0.94), gray(0.75), "chest", tint=MAIN)
    m.both(tube([(0.26, 0, 0.92), (0.286, 0, 0.8), (0.297, 0, 0.7)], [0.09, 0.078, 0.072], 8), gray(1), "arm_L", tint=MAIN)
    m.both(tube([(0.297, 0, 0.71), (0.302, 0, 0.57)], [0.072, 0.068], 8), gray(0.95), "fore_L", tint=MAIN)
    m.both(turned([(0.07, 0), (0.08, 0.01), (0.08, 0.04), (0.07, 0.05)], 8).at(0.302, 0, 0.555), gray(0.7), "fore_L", tint=MAIN)
    m.add(box(0.395, 0.285, 0.055, 0.02).at(0, 0, 0.575), LEATHER, "hips")
    m.add(box(0.08, 0.03, 0.065, 0.012).at(0, -0.145, 0.575), GOLD, "hips", metal=1.0)
    m.add(box(0.09, 0.07, 0.1, 0.025).at(0.16, -0.13, 0.52), "#80542f", "hips")
    m.use("trousers")
    m.add(box(0.34, 0.24, 0.13, 0.05).at(0, 0, 0.49), gray(0.9), "hips", tint=LEGS)
    m.both(tube([(0.11, 0, 0.5), (0.12, 0, 0.29)], [0.098, 0.088], 8), gray(1), "leg_L", tint=LEGS)
    m.both(tube([(0.12, 0, 0.3), (0.12, 0, 0.14)], [0.086, 0.078], 8), gray(0.94), "shin_L", tint=LEGS)
    m.use("boots")
    m.both(tube([(0.12, 0, 0.2), (0.12, 0, 0.1)], [0.092, 0.088], 8), gray(1), "shin_L", tint=BOOTS)
    m.both(turned([(0.09, 0), (0.104, 0.012), (0.104, 0.045), (0.09, 0.055)], 8).at(0.12, 0, 0.185), gray(1.25), "shin_L", tint=BOOTS)
    m.both(box(0.15, 0.25, 0.11, 0.045, top=0.86, steps=2).at(0.12, -0.045, 0.062), gray(1), "foot_L", tint=BOOTS)
    m.both(box(0.16, 0.26, 0.03, 0.01).at(0.12, -0.045, 0.015), gray(0.5), "foot_L", tint=BOOTS)
    m.use("gloves")
    m.both(box(0.1, 0.125, 0.115, 0.035, steps=2).at(0.302, -0.005, 0.505), gray(1), "hand_L", tint=HANDS)
    m.both(box(0.045, 0.055, 0.075, 0.018).at(0.258, -0.055, 0.52), gray(0.94), "hand_L", tint=HANDS)
    m.both(turned([(0.075, 0), (0.095, 0.05), (0.09, 0.09), (0.075, 0.095)], 8).at(0.302, 0, 0.555), gray(1.1), "fore_L", tint=HANDS)

    hair(m)
    headwear(m)
    armor(m)
    m.use("cloak")
    cloth = tube([(0, 0.15, 0.97), (0, 0.2, 0.8), (0, 0.23, 0.62)], [(0.17, 0.035), (0.23, 0.035), (0.25, 0.032)], 10, ends=False)
    m.add(cloth, gray(1), "cape", tint=MAIN)
    m.add(tube([(0, 0.23, 0.63), (0, 0.255, 0.42), (0, 0.27, 0.24)], [(0.25, 0.032), (0.27, 0.03), (0.285, 0.026)], 10, ends=False), gray(0.92), "cape2", tint=MAIN)
    m.add(ring(0.16, 0.045, 12, 6, flat=0.8).size(1.15, 1.0, 1.0).at(0, 0.01, 0.975), gray(0.82), "chest", tint=MAIN)
    m.add(ball(0.04, 0.025, 0.04, 8, 5).at(0, -0.17, 0.965), GOLD, "chest", metal=1.0)
    m.use("apron")
    m.add(box(0.3, 0.02, 0.26, 0.01, top=0.82).at(0, -0.15, 0.82), gray(1), "chest", tint=MAIN)
    m.add(box(0.38, 0.025, 0.33, 0.01, top=0.9).at(0, -0.155, 0.44), gray(0.94), "hips", tint=MAIN)
    m.add(box(0.16, 0.03, 0.09, 0.015).at(0, -0.17, 0.46), gray(0.8), "hips", tint=MAIN)
    m.use("skirt")
    m.add(turned([(0.21, 0.56), (0.25, 0.4), (0.3, 0.2), (0.33, 0.06), (0.3, 0.055), (0.18, 0.5)], 12).size(1, 0.86, 1), gray(1), "hips", tint=MAIN)
    m.add(ring(0.325, 0.018, 12, 5).size(1, 0.86, 1).at(0, 0, 0.075), gray(1.35), "hips", tint=MAIN)
    m.export("people")


def hair(m):
    c = gray(1)
    # Short, with a few tufts.
    m.use("hair_short")
    m.add(box(0.5, 0.45, 0.2, 0.09, top=0.84, steps=2).at(0, 0.015, 1.385), c, "head", tint=HAIR)
    m.add(box(0.49, 0.16, 0.3, 0.07, steps=2).at(0, 0.16, 1.24), gray(0.86), "head", tint=HAIR)
    for x, turn, z in ((-0.15, 16, 1.36), (-0.02, 4, 1.372), (0.12, -14, 1.365)):
        m.add(box(0.15, 0.09, 0.12, 0.035, top=0.7).rot(28, turn).at(x, -0.205, z), gray(1.12), "head", tint=HAIR)
    m.both(box(0.05, 0.1, 0.14, 0.02, top=1.3).at(0.235, -0.05, 1.3), gray(0.95), "head", tint=HAIR)
    m.use("hair_long")
    m.add(box(0.51, 0.46, 0.2, 0.1, top=0.8, steps=2).at(0, 0.015, 1.385), c, "head", tint=HAIR)
    m.add(box(0.5, 0.17, 0.52, 0.07, top=1.06, steps=2).at(0, 0.18, 1.13), gray(0.9), "head", tint=HAIR)
    m.both(box(0.07, 0.17, 0.42, 0.03, top=1.2).at(0.24, -0.03, 1.17), gray(0.98), "head", tint=HAIR)
    m.both(box(0.24, 0.08, 0.13, 0.035, top=0.8).rot(24, 24).at(0.12, -0.2, 1.365), gray(1.1), "head", tint=HAIR)
    m.use("hair_bun")
    m.add(box(0.5, 0.45, 0.2, 0.1, top=0.8, steps=2).at(0, 0.015, 1.38), c, "head", tint=HAIR)
    m.add(box(0.48, 0.14, 0.28, 0.06, steps=2).at(0, 0.17, 1.25), gray(0.9), "head", tint=HAIR)
    m.add(ball(0.12, 0.11, 0.11, 10, 7).at(0, 0.2, 1.48), gray(1.05), "head", tint=HAIR)
    m.add(ring(0.08, 0.02, 10, 5).rot(-40).at(0, 0.16, 1.42), "#b9483c", "head")
    m.add(box(0.44, 0.07, 0.08, 0.03).rot(20).at(0, -0.2, 1.39), gray(1.1), "head", tint=HAIR)
    m.use("beard")
    m.add(box(0.42, 0.12, 0.2, 0.05, top=1.12, steps=2).at(0, -0.19, 1.04), c, "head", tint=HAIR)
    m.add(box(0.26, 0.1, 0.16, 0.045, top=1.3).at(0, -0.2, 0.93), gray(0.92), "head", tint=HAIR)
    m.both(box(0.12, 0.05, 0.045, 0.018).rot(0, 14).at(0.055, -0.235, 1.115), gray(1.12), "head", tint=HAIR)


def headwear(m):
    c = gray(1)
    m.use("head_cloth")
    # A hood with a deep opening and a tip that hangs back.
    m.add(tube([(0, -0.19, 1.2), (0, -0.05, 1.23), (0, 0.13, 1.24), (0, 0.25, 1.2)], [(0.275, 0.285), (0.29, 0.295), (0.26, 0.27), (0.15, 0.17)], 12, ends=False).bend(lambda v: v), c, "head", tint=MAIN)
    m.add(ring(0.272, 0.035, 16, 6).size(1, 1.04, 1).rot(90).at(0, -0.195, 1.2), gray(1.25), "head", tint=MAIN)
    m.add(tube([(0, 0.2, 1.28), (0, 0.33, 1.25), (0, 0.38, 1.13)], [0.13, 0.085, 0.03], 8), gray(0.9), "head", tint=MAIN)
    m.use("head_leather")
    m.add(turned([(0.262, 0), (0.268, 0.05), (0.25, 0.13), (0.18, 0.205), (0.07, 0.235), (0, 0.24)], 12).size(1, 0.95, 1).at(0, 0.005, 1.27), c, "head", tint=MAIN)
    m.add(ring(0.265, 0.026, 14, 6).size(1, 0.96, 1).at(0, 0.005, 1.285), gray(0.66), "head", tint=MAIN)
    m.add(box(0.05, 0.48, 0.05, 0.015).at(0, 0, 1.5).bend(lambda v: (v.x, v.y, v.z - 1.1 * v.y * v.y)), gray(0.7), "head", tint=MAIN)
    m.both(box(0.05, 0.15, 0.2, 0.02, top=1.15).at(0.245, 0.02, 1.19), gray(0.85), "head", tint=MAIN)
    m.use("head_plate")
    m.add(turned([(0.265, 0), (0.275, 0.16), (0.24, 0.27), (0.15, 0.335), (0, 0.36)], 12).size(1, 0.97, 1).at(0, 0, 1.17), c, "head", tint=MAIN, metal=1.0)
    m.add(box(0.5, 0.42, 0.24, 0.06, top=1.05).at(0, 0.055, 1.08), gray(0.9), "head", tint=MAIN, metal=1.0)
    m.add(box(0.06, 0.05, 0.3, 0.015).at(0, -0.262, 1.2), gray(1.2), "head", tint=MAIN, metal=1.0)
    m.both(box(0.13, 0.06, 0.2, 0.02).rot(0, 0, -24).at(0.18, -0.215, 1.07), gray(0.95), "head", tint=MAIN, metal=1.0)
    m.add(ring(0.272, 0.024, 16, 6).size(1, 0.97, 1).at(0, 0, 1.325), gray(1.35), "head", tint=MAIN, metal=1.0)
    # A plume on the crest.
    for i in range(5):
        m.add(box(0.07, 0.14, 0.17, 0.03, top=0.7).rot(-i * 26 + 10).at(0, -0.12 + i * 0.085, 1.58 - 0.02 * i * i * 0.9), gray(1.0 - 0.06 * i), "head", tint=SECOND)
    m.use("head_crown")
    m.add(turned([(0.265, 0), (0.28, 0.1), (0.262, 0.1), (0.25, 0.0)], 14).size(1, 0.96, 1).at(0, 0, 1.34), GOLD, "head", metal=1.0)
    for i in range(7):
        import math
        a = math.tau * i / 7 - math.pi / 2
        m.add(cone(0.045, 0.13, around=5).at(math.cos(a) * 0.268, math.sin(a) * 0.257, 1.43), GOLD, "head", metal=1.0)
        m.add(ball(0.024, None, None, 6, 4).at(math.cos(a) * 0.282, math.sin(a) * 0.27, 1.39), gray(1), "head", tint=SECOND, glow=0.5)
    m.use("hat_straw")
    m.add(turned([(0.46, 0), (0.465, 0.02), (0.25, 0.055), (0.235, 0.15), (0.15, 0.2), (0, 0.21)], 14).at(0, 0, 1.34), "#dcb968", "head")
    m.add(ring(0.24, 0.022, 14, 5).at(0, 0, 1.41), gray(1), "head", tint=MAIN)
    m.use("hat_pointed")
    m.add(turned([(0.44, 0), (0.44, 0.02), (0.25, 0.05), (0.2, 0.2)], 14).at(0, 0, 1.34), c, "head", tint=MAIN)
    m.add(tube([(0, 0, 1.5), (0, 0.03, 1.7), (0.05, 0.12, 1.86), (0.09, 0.22, 1.9)], [0.205, 0.125, 0.06, 0.02], 10), gray(0.96), "head", tint=MAIN)
    m.add(ring(0.232, 0.028, 14, 5).at(0, 0, 1.42), GOLD, "head")


def armor(m):
    c = gray(1)
    m.use("chest_leather")
    m.add(box(0.43, 0.3, 0.3, 0.09, top=1.06, steps=2).at(0, 0, 0.815), c, "chest", tint=MAIN)
    m.both(box(0.15, 0.2, 0.09, 0.035, top=0.8).rot(0, 20).at(0.285, 0, 0.935), gray(0.8), "arm_L", tint=MAIN)
    m.add(box(0.05, 0.32, 0.42, 0.015).rot(0, 42).at(0, 0, 0.8), gray(0.5), "chest", tint=MAIN)
    for i in range(4):
        m.add(box(0.09, 0.03, 0.17, 0.015, top=1.1).at(-0.15 + i * 0.1, -0.145, 0.47), gray(0.84 if i % 2 else 0.72), "hips", tint=MAIN)
        m.add(box(0.09, 0.03, 0.17, 0.015, top=1.1).at(-0.15 + i * 0.1, 0.145, 0.47), gray(0.84 if i % 2 else 0.72), "hips", tint=MAIN)
    m.use("chest_plate")
    m.add(box(0.46, 0.33, 0.31, 0.1, top=1.06, steps=2).at(0, 0, 0.82), c, "chest", tint=MAIN, metal=1.0)
    m.add(box(0.06, 0.05, 0.27, 0.018, top=1.4).at(0, -0.165, 0.82), gray(1.3), "chest", tint=MAIN, metal=1.0)
    m.both(ball(0.145, 0.15, 0.115, 10, 6).at(0.3, 0, 0.935), c, "arm_L", tint=MAIN, metal=1.0)
    m.both(ring(0.132, 0.02, 12, 5).rot(0, 12).at(0.315, 0, 0.9), gray(1.4), "arm_L", tint=MAIN, metal=1.0)
    m.both(box(0.135, 0.15, 0.13, 0.03, top=1.1).at(0.3, 0, 0.63), gray(0.9), "fore_L", tint=MAIN, metal=1.0)
    m.add(box(0.42, 0.31, 0.07, 0.025).at(0, 0, 0.6), gray(0.6), "hips", tint=MAIN, metal=1.0)
    m.both(box(0.16, 0.06, 0.2, 0.02, top=0.9).rot(-8).at(0.11, -0.14, 0.48), gray(0.92), "leg_L", tint=MAIN, metal=1.0)
    m.both(box(0.06, 0.22, 0.2, 0.02, top=0.9).rot(0, -10).at(0.215, 0, 0.48), gray(0.85), "leg_L", tint=MAIN, metal=1.0)
    m.add(ball(0.035, 0.02, 0.045, 8, 5).at(0, -0.196, 0.87), c, "chest", tint=SECOND, glow=0.6)
    m.use("robe")
    m.add(box(0.43, 0.3, 0.31, 0.1, top=1.04, steps=2).at(0, 0, 0.82), c, "chest", tint=MAIN)
    m.add(turned([(0.2, 0.68), (0.215, 0.56), (0.26, 0.38), (0.315, 0.16), (0.33, 0.07), (0.3, 0.06), (0.17, 0.6)], 12).size(1, 0.84, 1), gray(0.92), "hips", tint=MAIN)
    m.add(ring(0.325, 0.02, 12, 5).size(1, 0.84, 1).at(0, 0, 0.085), gray(1.5), "hips", tint=MAIN)
    m.add(box(0.1, 0.02, 0.46, 0.008, top=0.8).at(0, -0.235, 0.34).rot(0).bend(lambda v: (v.x, v.y + 0.16 * (v.z - 0.1), v.z)), gray(1.45), "hips", tint=MAIN)
    m.both(tube([(0.298, 0, 0.72), (0.305, 0, 0.6), (0.31, 0.01, 0.53)], [0.085, 0.105, 0.125], 9, ends=False), gray(0.95), "fore_L", tint=MAIN)
    m.add(box(0.41, 0.3, 0.05, 0.02).at(0, 0, 0.6), GOLD, "hips")


# ---------------------------------------------------------------- creatures


def goblin():
    m = rigs.two_legs(Model("goblin"), hip=0.36, chest=0.5, neck=0.68, shoulder=(0.24, 0.64), elbow=0.46, hand=0.27, leg=0.12, knee=0.2, ankle=0.07, front=-0.04)
    skin, cloth = gray(1), "#5b4331"
    m.add(box(0.36, 0.29, 0.3, 0.11, top=0.9, steps=2).at(0, -0.01, 0.55), skin, "chest", tint=MAIN)
    m.add(ball(0.2, 0.17, 0.15, 10, 7).at(0, -0.03, 0.44), gray(1.14), "hips", tint=MAIN)
    m.add(box(0.37, 0.3, 0.13, 0.04, top=0.92).at(0, 0, 0.33), cloth, "hips")
    m.add(box(0.2, 0.03, 0.17, 0.01, top=1.3).at(0, -0.16, 0.25), "#7b5a3c", "hips")
    m.add(box(0.06, 0.32, 0.36, 0.015).rot(0, -40).at(0, -0.01, 0.56), LEATHER, "chest")
    # A wide head with huge ears and a long nose.
    m.add(box(0.5, 0.4, 0.36, 0.15, top=0.86, steps=3).at(0, -0.06, 0.87), skin, "head", tint=MAIN)
    m.both(plate([(0, -0.07), (0.16, -0.05), (0.36, 0.1), (0.15, 0.1), (0, 0.08)], 0.05, 0.015).rot(0, 0, -18).at(0.21, 0.0, 0.88), skin, "head", tint=MAIN)
    m.both(plate([(0, -0.035), (0.13, -0.02), (0.24, 0.055), (0.12, 0.055), (0, 0.04)], 0.055, 0.02).rot(0, 0, -18).at(0.23, -0.012, 0.885), gray(1.3), "head", tint=MAIN)
    m.add(tube([(0, -0.24, 0.88), (0, -0.35, 0.845), (0, -0.4, 0.81)], [0.05, 0.045, 0.028], 7), gray(1.18), "head", tint=MAIN)
    face(m, 0.92, -0.255, 0.115, 1.25, "#f6d34a", 0.7, (gray(0.6), MAIN), white=False)
    m.both(ball(0.014, 0.01, 0.036, 6, 4).at(0.112, -0.275, 0.915), DARK, "head")
    m.add(box(0.34, 0.24, 0.1, 0.04, top=1.1).at(0, -0.12, 0.72), gray(0.9), "jaw", tint=MAIN)
    m.both(cone(0.022, 0.075, around=5).at(0.1, -0.235, 0.75), BONE, "jaw")
    m.add(tube([(0, 0.02, 1.02), (0, 0.06, 1.12), (0, 0.14, 1.15)], [0.05, 0.04, 0.015], 6), DARK, "head")
    limbs(m, gray(0.96), gray(0.9), 0.062, 0.07, MAIN, MAIN, (0.24, 0.64), 0.46, 0.27, 0.12, 0.34, 0.2, 0.07)
    m.both(box(0.1, 0.12, 0.11, 0.035).at(0.268, -0.03, 0.27), skin, "hand_L", tint=MAIN)
    m.both(turned([(0.07, 0), (0.075, 0.06), (0.066, 0.065)], 8).at(0.266, -0.028, 0.33), LEATHER, "fore_L")
    m.both(box(0.13, 0.25, 0.08, 0.03, top=0.8).at(0.12, -0.05, 0.045), skin, "foot_L", tint=MAIN)
    # A notched knife.
    knife = blade(0.34, 0.085, 0.022, 0.4, curve=-0.05).at(0, 0, 0.05) + box(0.05, 0.13, 0.03, 0.01).at(0, 0, 0.045)
    m.add(knife.rot(90).at(-0.268, -0.06, 0.27), STEEL, "hand_R", metal=1.0)
    m.add(box(0.04, 0.05, 0.14, 0.012).rot(90).at(-0.268, -0.03, 0.27), WOOD, "hand_R")
    rigs.creature_people(m, "slash", hunch=12)
    m.export("creatures")


def robed(m, tint=MAIN):
    """Long clothes that hide the legs."""
    m.add(box(0.44, 0.3, 0.32, 0.1, top=1.0, steps=2).at(0, 0, 0.82), gray(1), "chest", tint=tint)
    m.add(turned([(0.2, 0.68), (0.215, 0.56), (0.27, 0.36), (0.34, 0.14), (0.35, 0.05), (0.31, 0.04), (0.17, 0.6)], 12).size(1, 0.86, 1), gray(0.92), "hips", tint=tint)
    m.both(tube([(0.25, 0, 0.92), (0.286, 0, 0.8), (0.297, 0, 0.7)], [0.095, 0.085, 0.08], 8), gray(1), "arm_L", tint=tint)
    m.both(tube([(0.298, 0, 0.72), (0.305, 0, 0.6), (0.312, 0.01, 0.53)], [0.082, 0.11, 0.135], 9, ends=False), gray(0.96), "fore_L", tint=tint)
    m.both(box(0.15, 0.25, 0.1, 0.04).at(0.12, -0.06, 0.055), "#3a2c26", "foot_L")
    m.both(box(0.1, 0.1, 0.2, 0.03).at(0.12, 0, 0.18), "#2c2530", "shin_L")


def mage():
    m = rigs.two_legs(Model("mage"))
    robed(m)
    m.add(ring(0.345, 0.022, 12, 5).size(1, 0.86, 1).at(0, 0, 0.07), GOLD, "hips")
    m.add(box(0.1, 0.03, 0.5, 0.01, top=0.7).at(0, -0.21, 0.34).bend(lambda v: (v.x, v.y + 0.2 * (v.z - 0.2), v.z)), gray(1.5), "hips", tint=MAIN)
    m.add(box(0.42, 0.31, 0.06, 0.02).at(0, 0, 0.6), LEATHER, "hips")
    m.add(turned([(0.26, 0), (0.25, 0.05), (0.15, 0.13), (0.1, 0.14)], 12).size(1, 0.8, 1).at(0, 0, 0.87), gray(0.62), "chest", tint=MAIN)
    # A face in the shadow of a deep hood, with burning eyes.
    m.add(box(0.4, 0.3, 0.4, 0.12, steps=2).at(0, -0.02, 1.19), "#16121c", "head", shade=0.0)
    face(m, 1.2, -0.175, 0.085, 0.95, "#ffe9a0", 1.0, white=False)
    m.add(tube([(0, -0.17, 1.2), (0, -0.04, 1.23), (0, 0.13, 1.25), (0, 0.25, 1.2)], [(0.25, 0.27), (0.285, 0.3), (0.26, 0.27), (0.14, 0.16)], 12, ends=False), gray(1), "head", tint=MAIN)
    m.add(ring(0.255, 0.035, 16, 6).size(1, 1.06, 1).rot(90).at(0, -0.175, 1.2), gray(1.4), "head", tint=MAIN)
    m.add(tube([(0, 0.02, 1.45), (0, 0.15, 1.58), (0, 0.3, 1.55), (0, 0.38, 1.44)], [0.17, 0.115, 0.06, 0.02], 9), gray(0.92), "head", tint=MAIN)
    m.both(box(0.09, 0.11, 0.1, 0.03).at(0.308, -0.01, 0.49), "#c79a78", "hand_L")
    # The staff with a floating stone.
    staff = tube([(0, 0, -0.62), (0.012, 0, -0.2), (-0.01, 0, 0.3), (0, 0, 0.66)], [0.024, 0.027, 0.026, 0.03], 7)
    m.add(staff.rot(38).at(-0.308, -0.03, 0.49), WOOD, "hand_R")
    claw = tube([(0, 0, 0.64), (0.09, 0, 0.74), (0.085, 0, 0.88), (0.03, 0, 0.93)], [0.026, 0.024, 0.02, 0.01], 6)
    m.add((claw + claw.flip()).rot(38).at(-0.308, -0.03, 0.49), WOOD, "hand_R")
    m.add(rock(0.055, 0.055, 0.08, 0.0).at(0, 0, 0.8).rot(38).at(-0.308, -0.03, 0.49), gray(1.6), "hand_R", tint=MAIN, glow=0.9)
    rigs.creature_people(m, "smash")
    m.export("creatures")


def bandit():
    m = rigs.two_legs(Model("bandit"))
    m.add(box(0.4, 0.28, 0.29, 0.09, top=1.06, steps=2).at(0, 0, 0.82), gray(1), "chest", tint=MAIN)
    m.add(box(0.37, 0.26, 0.24, 0.08, steps=2).at(0, 0, 0.61), gray(0.72), "hips", tint=MAIN)
    for i in range(4):
        for y in (-0.145, 0.145):
            m.add(box(0.095, 0.03, 0.17 + 0.03 * (i % 2), 0.012, top=1.15).at(-0.15 + i * 0.1, y, 0.46), gray(0.62 if i % 2 else 0.8), "hips", tint=MAIN)
    m.add(box(0.4, 0.3, 0.06, 0.02).at(0, 0, 0.57), LEATHER, "hips")
    m.add(box(0.06, 0.31, 0.44, 0.015).rot(0, 40).at(0, 0, 0.8), LEATHER, "chest")
    m.both(box(0.07, 0.05, 0.1, 0.02).at(0.15, -0.15, 0.53), "#86592f", "hips")
    m.add(box(0.44, 0.4, 0.42, 0.14, steps=3).at(0, -0.01, 1.19), "#c99873", "head")
    face(m, 1.24, -0.212, 0.1, 0.95, DARK, 0.0, ("#3b2618", KEEP))
    # A scarf over the mouth and a hood.
    m.add(box(0.47, 0.42, 0.17, 0.06, top=1.0).at(0, -0.02, 1.06), gray(0.5), "head", tint=MAIN)
    m.add(ring(0.17, 0.055, 12, 6, flat=0.9).size(1.1, 1, 1).at(0, 0, 0.99), gray(0.5), "chest", tint=MAIN)
    m.add(tube([(0, -0.16, 1.27), (0, -0.03, 1.27), (0, 0.13, 1.24), (0, 0.24, 1.17)], [(0.255, 0.235), (0.278, 0.27), (0.255, 0.26), (0.15, 0.17)], 12, ends=False).bend(lambda v: (v.x, v.y + max(1.2 - v.z, 0) * 0.35, v.z)), gray(0.84), "head", tint=MAIN)
    m.add(tube([(0, -0.19, 1.45), (0, -0.05, 1.53), (0, 0.16, 1.5), (0, 0.3, 1.36)], [0.05, 0.085, 0.09, 0.04], 8), gray(0.8), "head", tint=MAIN)
    limbs(m, gray(0.55), "#4a3b35", leg_tint=KEEP)
    m.both(box(0.12, 0.135, 0.15, 0.03, top=1.1).at(0.3, 0, 0.62), LEATHER, "fore_L")
    m.both(box(0.15, 0.19, 0.08, 0.03, top=0.8).rot(0, 20).at(0.285, 0, 0.94), LEATHER, "arm_L")
    m.both(box(0.09, 0.115, 0.105, 0.03).at(0.302, -0.005, 0.505), "#3f2f28", "hand_L")
    m.both(box(0.15, 0.25, 0.11, 0.04, top=0.86).at(0.12, -0.045, 0.06), "#35261e", "foot_L")
    m.both(tube([(0.12, 0, 0.22), (0.12, 0, 0.1)], [0.1, 0.09], 8), "#45322a", "shin_L")
    sword = blade(0.56, 0.1, 0.025, 0.34, root=0.75, curve=-0.13).at(0, 0, 0.07)
    m.add(sword.rot(90).at(-0.302, -0.03, 0.5), STEEL, "hand_R", metal=1.0)
    m.add((box(0.06, 0.17, 0.035, 0.012).at(0, 0, 0.07) + ball(0.032, None, None, 6, 5).at(0, 0, -0.11)).rot(90).at(-0.302, -0.03, 0.5), GOLD, "hand_R", metal=1.0)
    m.add(box(0.04, 0.05, 0.17, 0.012).rot(90).at(-0.302, 0.0, 0.5), "#3b2618", "hand_R")
    rigs.creature_people(m, "slash", hunch=5)
    m.export("creatures")


def knight():
    m = rigs.two_legs(Model("knight"))
    c = gray(1)
    steel = dict(metal=1.0)
    m.add(box(0.47, 0.33, 0.32, 0.1, top=1.08, steps=2).at(0, 0, 0.82), STEEL, "chest", **steel)
    m.add(box(0.06, 0.05, 0.28, 0.018, top=1.4).at(0, -0.168, 0.82), "#dfe4ec", "chest", **steel)
    m.add(box(0.38, 0.27, 0.2, 0.06).at(0, 0, 0.6), IRON, "hips", **steel)
    # A tabard in the color of the side.
    m.add(box(0.22, 0.34, 0.4, 0.02, top=0.94).at(0, 0, 0.82), c, "chest", tint=MAIN)
    m.add(box(0.24, 0.03, 0.4, 0.012, top=0.9).at(0, -0.165, 0.42), c, "hips", tint=MAIN)
    m.add(box(0.24, 0.03, 0.4, 0.012, top=0.9).at(0, 0.165, 0.42), gray(0.8), "hips", tint=MAIN)
    m.add(box(0.05, 0.012, 0.16, 0.004).at(0, -0.187, 0.86) + box(0.14, 0.012, 0.05, 0.004).at(0, -0.187, 0.88), GOLD, "chest", **steel)
    m.add(box(0.42, 0.31, 0.06, 0.02).at(0, 0, 0.61), LEATHER, "hips")
    m.both(ball(0.155, 0.16, 0.125, 10, 6).at(0.3, 0, 0.94), STEEL, "arm_L", **steel)
    m.both(ring(0.142, 0.022, 12, 5).rot(0, 12).at(0.318, 0, 0.9), GOLD, "arm_L", **steel)
    limbs(m, IRON, IRON, 0.07, 0.082, KEEP, KEEP)
    m.both(box(0.14, 0.155, 0.15, 0.035, top=1.12).at(0.3, 0, 0.625), STEEL, "fore_L", **steel)
    m.both(box(0.1, 0.125, 0.11, 0.03).at(0.302, -0.005, 0.505), IRON, "hand_L", **steel)
    m.both(box(0.165, 0.19, 0.16, 0.04, top=0.94).at(0.12, -0.01, 0.22), STEEL, "shin_L", **steel)
    m.both(ball(0.07, 0.05, 0.065, 8, 5).at(0.12, -0.085, 0.3), "#dfe4ec", "shin_L", **steel)
    m.both(box(0.16, 0.27, 0.11, 0.04, top=0.82).at(0.12, -0.05, 0.06), STEEL, "foot_L", **steel)
    # The great helm, with a slit that glows a little.
    m.add(turned([(0.24, 0), (0.262, 0.04), (0.27, 0.24), (0.245, 0.37), (0.15, 0.44), (0, 0.46)], 12).size(1, 0.98, 1).at(0, 0, 1.0), STEEL, "head", **steel)
    m.add(box(0.37, 0.06, 0.045, 0.01).at(0, -0.245, 1.235), DARK, "head", shade=0.0)
    m.both(box(0.055, 0.02, 0.022, 0.006).at(0.085, -0.275, 1.235), gray(2.2), "head", tint=MAIN, glow=0.9)
    m.add(box(0.05, 0.05, 0.36, 0.014).at(0, -0.262, 1.19), GOLD, "head", **steel)
    m.add(box(0.4, 0.05, 0.035, 0.01).at(0, -0.255, 1.275), GOLD, "head", **steel)
    for i in range(3):
        m.both(ball(0.014, 0.01, 0.014, 5, 4).at(0.07 + 0.045 * i, -0.262 + 0.014 * i * i, 1.12), DARK, "head")
    for i in range(6):
        m.add(box(0.08, 0.15, 0.2, 0.035, top=0.66).rot(-i * 24 + 24).at(0, -0.15 + i * 0.085, 1.535 + 0.06 * i - 0.022 * i * i), gray(1.08 - 0.06 * i), "head", tint=MAIN)
    m.add(tube([(0, 0.19, 0.97), (0, 0.235, 0.8), (0, 0.255, 0.62)], [(0.18, 0.03), (0.24, 0.03), (0.26, 0.028)], 10, ends=False), gray(0.8), "cape", tint=MAIN)
    m.add(tube([(0, 0.255, 0.63), (0, 0.275, 0.42), (0, 0.29, 0.22)], [(0.26, 0.028), (0.28, 0.026), (0.3, 0.022)], 10, ends=False), gray(0.72), "cape2", tint=MAIN)
    sword = blade(0.68, 0.1, 0.028, 0.18).at(0, 0, 0.08)
    m.add(sword.rot(90).at(-0.302, -0.03, 0.5), "#dfe4ec", "hand_R", **steel)
    m.add((box(0.05, 0.26, 0.04, 0.014).at(0, 0, 0.08) + ball(0.036, None, None, 6, 5).at(0, 0, -0.13)).rot(90).at(-0.302, -0.03, 0.5), GOLD, "hand_R", **steel)
    m.add(box(0.04, 0.045, 0.2, 0.012).rot(90).at(-0.302, 0.0, 0.5), LEATHER, "hand_R")
    shield = plate([(-0.2, 0.24), (0, 0.28), (0.2, 0.24), (0.19, -0.02), (0.1, -0.22), (0, -0.3), (-0.1, -0.22), (-0.19, -0.02)], 0.05, 0.03, 0.82)
    m.add(shield.copy().rot(0, 0, 70).at(0.39, -0.03, 0.6), STEEL, "fore_L", **steel)
    m.add(shield.copy().size(0.8, 1.3, 0.8).rot(0, 0, 70).at(0.395, -0.032, 0.6), c, "fore_L", tint=MAIN)
    m.add(ball(0.05, 0.03, 0.05, 8, 5).rot(0, 0, 70).at(0.425, -0.042, 0.61), GOLD, "fore_L", **steel)
    rigs.creature_people(m, "slash")
    m.export("creatures")


def skeleton():
    m = rigs.two_legs(Model("skeleton"))
    c, d = gray(1), gray(0.72)
    bone = dict(tint=MAIN)
    # The skull.
    m.add(box(0.44, 0.42, 0.34, 0.15, top=0.94, steps=3).at(0, -0.01, 1.26), c, "head", **bone)
    m.add(box(0.27, 0.2, 0.12, 0.035).at(0, -0.12, 1.08), c, "head", **bone)
    m.both(ball(0.07, 0.04, 0.075, 8, 6).at(0.1, -0.2, 1.235), DARK, "head", shade=0.0)
    m.both(ball(0.03, 0.02, 0.034, 8, 5).at(0.1, -0.235, 1.235), "#8fe8ff", "head", glow=1.0, shade=0.0)
    m.add(cone(0.032, 0.06, around=3).rot(0, 0, 90).at(0, -0.222, 1.125), DARK, "head", shade=0.0)
    for i in range(4):
        m.add(box(0.045, 0.03, 0.05, 0.01).at(-0.084 + 0.056 * i, -0.215, 1.02), gray(1.1), "head", **bone)
        m.add(box(0.042, 0.03, 0.04, 0.01).at(-0.08 + 0.053 * i, -0.205, 0.972), gray(1.05), "jaw", **bone)
    m.add(box(0.26, 0.19, 0.06, 0.025).at(0, -0.11, 0.935), d, "jaw", **bone)
    m.both(box(0.03, 0.08, 0.13, 0.012).at(0.125, -0.05, 0.98), d, "jaw", **bone)
    # Spine, ribs and hips.
    m.add(tube([(0, 0.03, 0.46), (0, 0.05, 0.7), (0, 0.03, 0.98)], [0.04, 0.036, 0.034], 7), d, "chest", **bone)
    for i, wide in enumerate((0.16, 0.18, 0.165)):
        m.add(ring(wide, 0.026, 12, 5).size(1, 0.72, 1).rot(8).at(0, -0.01, 0.73 + i * 0.085), c, "chest", **bone)
    m.add(box(0.05, 0.035, 0.24, 0.012).at(0, -0.135, 0.82), c, "chest", **bone)
    m.both(tube([(0.03, -0.1, 0.94), (0.15, -0.04, 0.955), (0.26, 0, 0.92)], [0.024, 0.026, 0.034], 6), c, "chest", **bone)
    m.add(box(0.29, 0.17, 0.1, 0.04, top=1.15).at(0, 0, 0.49), d, "hips", **bone)
    for a, b, name, r in (((0.275, 0, 0.9), (0.295, 0, 0.71), "arm_L", 0.03), ((0.295, 0, 0.69), (0.302, 0, 0.55), "fore_L", 0.028), ((0.12, 0, 0.49), (0.12, 0, 0.3), "leg_L", 0.034), ((0.12, 0, 0.28), (0.12, 0, 0.1), "shin_L", 0.03)):
        middle = tuple((p + q) / 2 for p, q in zip(a, b))
        m.both(tube([a, middle, b], [r * 1.5, r * 0.9, r * 1.5], 7), c, name, **bone)
    m.both(box(0.09, 0.09, 0.11, 0.03).at(0.302, -0.005, 0.5), c, "hand_L", **bone)
    m.both(box(0.12, 0.24, 0.07, 0.03, top=0.7).at(0.12, -0.05, 0.04), c, "foot_L", **bone)
    # What is left of its armor.
    m.add(ball(0.13, 0.14, 0.1, 9, 5).at(0.29, 0, 0.95), "#7c5b3e", "arm_L", metal=0.6)
    m.add(ring(0.118, 0.018, 10, 5).rot(0, 12).at(0.3, 0, 0.92), "#a37b50", "arm_L", metal=0.6)
    m.add(box(0.3, 0.2, 0.05, 0.015).at(0, 0, 0.55), "#4b3626", "hips")
    for i, long in enumerate((0.2, 0.28, 0.17)):
        m.add(box(0.085, 0.02, long, 0.006, top=1.1).at(-0.09 + 0.09 * i, -0.095, 0.53 - long / 2), "#4e3b46", "hips")
        m.add(box(0.085, 0.02, long * 1.1, 0.006, top=1.1).at(0.09 - 0.09 * i, 0.095, 0.53 - long / 2), "#433240", "hips")
    sword = blade(0.56, 0.1, 0.026, 0.2).at(0, 0, 0.07).rough(0.012, 4)
    m.add(sword.rot(90).at(-0.302, -0.03, 0.5), "#97a08f", "hand_R", metal=0.8)
    m.add(box(0.05, 0.2, 0.04, 0.012).at(0, 0, 0.07).rot(90).at(-0.302, -0.03, 0.5), "#7c5b3e", "hand_R", metal=0.7)
    m.add(box(0.036, 0.04, 0.18, 0.01).rot(90).at(-0.302, 0.0, 0.5), "#3b2a20", "hand_R")
    rigs.creature_people(m, "slash", hunch=6)
    m.export("creatures")


def zombie():
    m = rigs.two_legs(Model("zombie"))
    c = gray(1)
    m.add(box(0.44, 0.3, 0.32, 0.1, top=1.05, steps=2).at(0, 0, 0.81), "#584a44", "chest")
    m.add(box(0.2, 0.05, 0.2, 0.04).at(0.05, -0.145, 0.78), gray(0.8), "chest", tint=MAIN)
    for i in range(3):
        m.add(box(0.15, 0.02, 0.022, 0.006).at(0.05, -0.17, 0.72 + 0.055 * i), BONE, "chest")
    m.add(box(0.4, 0.28, 0.24, 0.07, steps=2).at(0, 0, 0.59), "#4a3e3b", "hips")
    for i, long in enumerate((0.16, 0.24, 0.12, 0.2)):
        m.add(box(0.1, 0.03, long, 0.01, top=1.2).at(-0.15 + i * 0.1, -0.13, 0.52 - long / 2), "#584a44", "hips")
        m.add(box(0.1, 0.03, long, 0.01, top=1.2).at(0.15 - i * 0.1, 0.13, 0.52 - long / 2), "#4a3e3b", "hips")
    m.add(box(0.45, 0.42, 0.42, 0.14, steps=3).at(0, -0.01, 1.2), c, "head", tint=MAIN)
    m.both(ball(0.066, 0.03, 0.06, 8, 6).at(0.1, -0.208, 1.24), gray(0.4), "head", tint=MAIN, shade=0.0)
    m.add(ball(0.04, 0.02, 0.042, 8, 5).at(0.1, -0.232, 1.24), "#eaffc2", "head", glow=0.9, shade=0.0)
    m.add(ball(0.028, 0.02, 0.03, 8, 5).at(-0.1, -0.232, 1.235), "#eaffc2", "head", glow=0.9, shade=0.0)
    m.add(box(0.06, 0.03, 0.05, 0.015).at(0, -0.222, 1.16), gray(0.6), "head", tint=MAIN)
    m.add(box(0.28, 0.16, 0.05, 0.015).at(0, -0.15, 1.065), "#2a1216", "head", shade=0.0)
    for i in range(4):
        m.add(box(0.035, 0.025, 0.045, 0.008).at(-0.09 + 0.06 * i, -0.222, 1.07), BONE, "head")
    m.add(box(0.33, 0.25, 0.09, 0.035).at(0, -0.1, 0.99), gray(0.9), "jaw", tint=MAIN)
    for i in range(3):
        m.add(box(0.035, 0.025, 0.045, 0.008).at(-0.07 + 0.07 * i, -0.215, 1.035), BONE, "jaw")
    m.add(box(0.2, 0.2, 0.06, 0.02).rot(0, 20).at(0.13, 0.03, 1.41), gray(0.55), "head", tint=MAIN)
    for i in range(5):
        m.add(box(0.05, 0.05, 0.16, 0.012, top=1.2).rot(-20 - 9 * i, 12 * (i - 2)).at(-0.16 + 0.08 * i, 0.17, 1.33), "#3a3532", "head")
    limbs(m, gray(0.94), "#3c3a44", 0.07, 0.08, MAIN, KEEP)
    m.add(tube([(-0.26, 0, 0.92), (-0.286, 0, 0.78)], [0.098, 0.1], 8), "#584a44", "arm_R")
    m.add(tube([(0.26, 0, 0.92), (0.286, 0, 0.83)], [0.098, 0.096], 8), "#584a44", "arm_L")
    m.both(box(0.1, 0.12, 0.11, 0.03).at(0.302, -0.005, 0.5), c, "hand_L", tint=MAIN)
    for i in range(3):
        m.both(cone(0.016, 0.07, around=5).rot(180).at(0.272 + 0.03 * i, -0.04, 0.46), BONE, "hand_L")
    m.both(box(0.15, 0.25, 0.1, 0.04, top=0.86).at(0.12, -0.045, 0.055), "#2f2724", "foot_L")
    rigs.creature_people(m, "slash", lean=6, heavy=1.35, hunch=14)
    # It walks with its arms out.
    reach = {"arm_L": (-74, 6, 6), "fore_L": (-14, 0, 0), "hand_L": (26, 0, 0), "arm_R": (-60, -6, -6), "fore_R": (-24, 0, 0), "hand_R": (26, 0, 0)}
    for i, (name, keys, again) in enumerate(m.clips):
        if name in ("walk", "run", "idle"):
            far = 1.0 if name != "idle" else 0.35
            m.clips[i] = (name, [(k[0], rigs.mixed(k[1], {b: tuple(a * far + (k[1][b][n] * 0.12) for n, a in enumerate(p)) for b, p in reach.items()})) for k in keys], again)
    m.export("creatures")


def imp():
    m = rigs.two_legs(Model("imp"), hip=0.34, chest=0.48, neck=0.66, shoulder=(0.19, 0.62), elbow=0.45, hand=0.28, leg=0.1, knee=0.2, ankle=0.06, front=-0.03)
    for side, x in (("L", 1), ("R", -1)):
        m.bone("wing_" + side, "chest", (0.08 * x, 0.12, 0.62))
    m.bone("tail", "hips", (0, 0.1, 0.34)).bone("tail2", "tail", (0, 0.32, 0.3))
    c = gray(1)
    m.add(box(0.3, 0.24, 0.28, 0.1, top=1.05, steps=2).at(0, 0, 0.53), c, "chest", tint=MAIN)
    m.add(ball(0.13, 0.1, 0.12, 9, 6).at(0, -0.05, 0.46), gray(1.35), "chest", tint=MAIN)
    m.add(box(0.26, 0.21, 0.15, 0.06).at(0, 0, 0.36), gray(0.85), "hips", tint=MAIN)
    m.add(box(0.44, 0.36, 0.34, 0.14, top=0.9, steps=3).at(0, -0.04, 0.85), c, "head", tint=MAIN)
    m.both(tube([(0.13, -0.02, 0.98), (0.21, 0.0, 1.08), (0.22, -0.04, 1.2)], [0.055, 0.04, 0.008], 7), "#3b2a33", "head")
    m.both(plate([(0, -0.05), (0.13, -0.02), (0.22, 0.08), (0.1, 0.07), (0, 0.05)], 0.04, 0.012).rot(0, 0, -20).at(0.2, 0.0, 0.86), gray(0.9), "head", tint=MAIN)
    face(m, 0.88, -0.215, 0.1, 1.25, "#ffdf5a", 1.0, (gray(0.5), MAIN), white=False)
    m.both(ball(0.012, 0.01, 0.045, 6, 4).at(0.1, -0.236, 0.88), DARK, "head")
    m.add(box(0.26, 0.03, 0.035, 0.01).at(0, -0.215, 0.765), "#3a0f14", "head", shade=0.0)
    for i in range(4):
        m.add(cone(0.018, 0.045, around=4).rot(180).at(-0.09 + 0.06 * i, -0.23, 0.785), WHITE, "head")
    m.add(box(0.3, 0.24, 0.07, 0.03).at(0, -0.07, 0.71), gray(0.92), "jaw", tint=MAIN)
    limbs(m, gray(0.95), gray(0.9), 0.05, 0.062, MAIN, MAIN, (0.19, 0.62), 0.45, 0.28, 0.1, 0.33, 0.2, 0.06)
    m.both(box(0.085, 0.1, 0.09, 0.03).at(0.213, -0.02, 0.275), c, "hand_L", tint=MAIN)
    for i in range(3):
        m.both(cone(0.014, 0.065, around=5).rot(180).at(0.185 + 0.028 * i, -0.05, 0.24), "#2c2228", "hand_L")
    m.both(box(0.11, 0.2, 0.07, 0.03, top=0.75).at(0.1, -0.045, 0.04), "#2c2228", "foot_L")
    wing = plate([(0, 0.02), (0.18, 0.24), (0.46, 0.3), (0.4, 0.12), (0.42, -0.02), (0.28, 0.0), (0.22, -0.14), (0.1, -0.08), (0, -0.06)], 0.02, 0.008, 0.9)
    m.both(wing.rot(0, 0, 24).at(0.06, 0.13, 0.62), gray(0.55), "wing_L", tint=MAIN)
    m.both(tube([(0.06, 0.12, 0.63), (0.22, 0.2, 0.86), (0.47, 0.31, 0.92)], [0.022, 0.02, 0.01], 6), gray(0.9), "wing_L", tint=MAIN)
    m.add(tube([(0, 0.08, 0.35), (0, 0.2, 0.3), (0, 0.33, 0.3)], [0.04, 0.03, 0.025], 7), c, "tail", tint=MAIN)
    m.add(tube([(0, 0.32, 0.3), (0, 0.45, 0.38), (0, 0.5, 0.5)], [0.025, 0.02, 0.016], 6), c, "tail2", tint=MAIN)
    m.add(plate([(-0.07, 0), (0, 0.13), (0.07, 0), (0, 0.03)], 0.03, 0.01).at(0, 0.5, 0.49), "#3b2a33", "tail2")
    rigs.creature_people(m, "slash", hunch=6)
    # Wings that beat and a tail that swings, on top of the rest.
    for i, (name, keys, again) in enumerate(m.clips):
        last = keys[-1][0]
        fresh = []
        for k in keys:
            t = k[0] / last
            beats = {"idle": 2, "walk": 2, "run": 2}.get(name, 2)
            s = rigs.wave(t * beats)
            still = name == "death" and t > 0.4
            fresh.append((k[0], rigs.mixed(k[1], {"wing_L": (0, 0 if not still else 20, 0 if still else 24 * s), "wing_R": (0, 0 if not still else -20, 0 if still else -24 * s), "tail": (8 * s, 12 * rigs.wave(t), 0), "tail2": (0, 18 * rigs.wave(t, -0.1), 0)})) + tuple(k[2:]))
        m.clips[i] = (name, fresh, again)
    m.export("creatures")


def giant():
    m = rigs.two_legs(Model("giant"), hip=0.5, chest=0.74, neck=1.08, shoulder=(0.42, 1.0), elbow=0.72, hand=0.42, leg=0.17, knee=0.28, ankle=0.09, front=-0.08)
    c = gray(1)
    m.add(box(0.72, 0.5, 0.44, 0.18, top=0.94, steps=3).at(0, -0.02, 0.92), c, "chest", tint=MAIN)
    m.add(ball(0.36, 0.33, 0.3, 12, 8).at(0, -0.06, 0.66), gray(1.16), "hips", tint=MAIN)
    m.both(box(0.24, 0.08, 0.15, 0.05).at(0.15, -0.25, 0.97), gray(1.1), "chest", tint=MAIN)
    m.add(ball(0.03, 0.015, 0.03, 6, 4).at(0, -0.385, 0.62), gray(0.6), "hips", tint=MAIN)
    # Skins around the waist, held by a rope with a skull.
    m.add(turned([(0.34, 0), (0.37, 0.14), (0.33, 0.18), (0.25, 0.17)], 12).size(1, 0.86, 1).at(0, -0.01, 0.36), "#6d4c31", "hips")
    for i in range(7):
        import math
        a = math.tau * i / 7 + 0.2
        m.add(box(0.2, 0.05, 0.2, 0.02, top=1.3).rot(0, 0, math.degrees(a) + 90).at(math.cos(a) * 0.33, math.sin(a) * 0.29 - 0.01, 0.34), "#7d5939" if i % 2 else "#5c3f29", "hips")
    m.add(ring(0.36, 0.03, 14, 6).size(1, 0.88, 1).at(0, -0.01, 0.53), "#b99a63", "hips")
    m.add(box(0.13, 0.1, 0.12, 0.04).at(0, -0.34, 0.5) + box(0.08, 0.07, 0.05, 0.015).at(0, -0.35, 0.43), BONE, "hips")
    m.both(ball(0.022, 0.015, 0.026, 6, 4).at(0.032, -0.392, 0.505), DARK, "hips")
    # A small head low between the shoulders, with a heavy jaw and tusks.
    m.add(box(0.36, 0.36, 0.3, 0.12, top=0.84, steps=3).at(0, -0.17, 1.24), c, "head", tint=MAIN)
    m.add(box(0.34, 0.09, 0.07, 0.025).at(0, -0.34, 1.3), gray(0.78), "head", tint=MAIN)
    face(m, 1.245, -0.35, 0.08, 0.8, "#ffd968", 0.5, white=False)
    m.add(box(0.1, 0.1, 0.09, 0.035).at(0, -0.37, 1.2), gray(1.12), "head", tint=MAIN)
    m.add(box(0.38, 0.3, 0.13, 0.05, top=0.94).at(0, -0.22, 1.1), gray(0.94), "jaw", tint=MAIN)
    m.both(cone(0.034, 0.13, around=6).rot(8, 8).at(0.11, -0.35, 1.13), BONE, "jaw")
    m.both(ball(0.035, 0.05, 0.065, 7, 5).at(0.19, -0.14, 1.23), gray(0.9), "head", tint=MAIN)
    m.both(tube([(0.13, -0.12, 1.36), (0.24, -0.12, 1.44), (0.25, -0.16, 1.56)], [0.05, 0.038, 0.008], 7), "#d8c9a4", "head")
    m.both(ball(0.17, 0.17, 0.16, 10, 7).at(0.42, -0.05, 1.0), c, "arm_L", tint=MAIN)
    m.both(tube([(0.43, -0.05, 0.98), (0.455, -0.05, 0.85), (0.462, -0.056, 0.72)], [0.14, 0.13, 0.11], 9), c, "arm_L", tint=MAIN)
    m.both(tube([(0.462, -0.056, 0.73), (0.468, -0.056, 0.6), (0.47, -0.056, 0.48)], [0.115, 0.14, 0.115], 9), gray(0.96), "fore_L", tint=MAIN)
    m.both(turned([(0.125, 0), (0.138, 0.04), (0.145, 0.1), (0.13, 0.13)], 9).at(0.47, -0.056, 0.48), "#5c3f29", "fore_L")
    m.both(box(0.19, 0.2, 0.17, 0.055, steps=2).at(0.47, -0.07, 0.4), gray(1.05), "hand_L", tint=MAIN)
    m.both(tube([(0.17, 0, 0.5), (0.17, 0, 0.28)], [0.17, 0.13], 9), c, "leg_L", tint=MAIN)
    m.both(tube([(0.17, 0, 0.3), (0.17, 0, 0.12)], [0.125, 0.12], 9), gray(0.94), "shin_L", tint=MAIN)
    m.both(box(0.24, 0.34, 0.13, 0.05, top=0.85, steps=2).at(0.17, -0.06, 0.07), gray(0.9), "foot_L", tint=MAIN)
    for i in range(3):
        m.both(box(0.06, 0.05, 0.05, 0.015).at(0.1 + 0.07 * i, -0.235, 0.04), BONE, "foot_L")
    club = tube([(0, 0, -0.2), (0, 0, 0.2), (0.01, 0, 0.5), (0, 0, 0.82)], [0.045, 0.06, 0.11, 0.15], 9).rough(0.012, 2)
    m.add(club.rot(90).at(-0.47, -0.09, 0.4), WOOD, "hand_R")
    for i in range(6):
        a = i * 60
        m.add(cone(0.03, 0.11, around=5).rot(90).at(0, -0.12, 0.6 + 0.07 * (i % 3)).rot(0, 0, a).rot(90).at(-0.47, -0.09, 0.4), STEEL, "hand_R", metal=1.0)
    rigs.creature_people(m, "smash", heavy=1.5, hunch=6)
    m.export("creatures")


def golem():
    m = rigs.two_legs(Model("golem"), hip=0.46, chest=0.66, neck=1.08, shoulder=(0.46, 1.02), elbow=0.7, hand=0.34, leg=0.19, knee=0.26, ankle=0.1, front=-0.06)
    c, d = gray(1), gray(0.74)
    stone = dict(tint=MAIN, smooth=20.0)
    shine = dict(tint=SECOND, glow=1.0, shade=0.0)
    m.add(box(0.84, 0.54, 0.5, 0.14, top=1.1).rough(0.022, 3).at(0, 0, 0.94), c, "chest", **stone)
    m.add(box(0.46, 0.38, 0.28, 0.09).rough(0.02, 5).at(0, 0, 0.6), d, "hips", **stone)
    m.add(box(0.5, 0.42, 0.2, 0.07).rough(0.02, 6).at(0, 0, 0.47), c, "hips", **stone)
    # A heart that glows through a crack, and light between the stones.
    m.add(rock(0.11, 0.07, 0.13, 0.05, 2).at(0, -0.285, 0.94), gray(1), "chest", **shine)
    m.add(plate([(-0.02, 0.1), (0.05, 0.2), (0.02, 0.22), (-0.06, 0.12)], 0.03).at(0.06, -0.29, 0.94), c, "chest", **shine)
    m.add(plate([(-0.03, -0.1), (-0.13, -0.2), (-0.09, -0.21), (0.01, -0.12)], 0.03).at(0, -0.285, 0.95), c, "chest", **shine)
    m.add(box(0.36, 0.34, 0.1, 0.03).at(0, 0, 0.72), c, "chest", **shine)
    m.add(box(0.36, 0.34, 0.27, 0.08, top=0.88).rough(0.018, 8).at(0, -0.17, 1.27), gray(1.08), "head", **stone)
    m.add(box(0.4, 0.14, 0.08, 0.025).rough(0.01, 9).at(0, -0.3, 1.35), d, "head", **stone)
    m.both(box(0.085, 0.03, 0.05, 0.012).rot(0, 8).at(0.09, -0.345, 1.275), c, "head", **shine)
    m.add(box(0.3, 0.28, 0.1, 0.03).rough(0.012, 10).at(0, -0.19, 1.13), d, "jaw", **stone)
    m.both(rock(0.24, 0.23, 0.21, 0.1, 11).at(0.48, 0, 1.06), c, "arm_L", **stone)
    m.both(box(0.22, 0.22, 0.28, 0.06).rough(0.018, 12).at(0.5, -0.04, 0.84), d, "arm_L", **stone)
    m.both(box(0.15, 0.15, 0.1, 0.02).at(0.505, -0.042, 0.69), c, "fore_L", **shine)
    m.both(box(0.28, 0.29, 0.34, 0.08, top=0.84).rough(0.02, 13).at(0.51, -0.05, 0.5), c, "fore_L", **stone)
    m.both(box(0.3, 0.32, 0.22, 0.08).rough(0.02, 14).at(0.515, -0.06, 0.27), gray(0.9), "hand_L", **stone)
    m.both(box(0.22, 0.24, 0.24, 0.06).rough(0.016, 15).at(0.19, 0, 0.35), d, "leg_L", **stone)
    m.both(box(0.27, 0.3, 0.2, 0.06, top=0.86).rough(0.016, 16).at(0.19, -0.01, 0.19), c, "shin_L", **stone)
    m.both(box(0.3, 0.38, 0.12, 0.04, top=0.85).rough(0.014, 17).at(0.19, -0.05, 0.06), gray(0.86), "foot_L", **stone)
    # Moss on the shoulders and a few sharp stones on the back.
    m.both(ball(0.2, 0.19, 0.07, 9, 5).rough(0.02, 3).at(0.47, 0.01, 1.22), "#6f9440", "arm_L")
    m.add(ball(0.24, 0.2, 0.05, 9, 5).rough(0.02, 4).at(0.05, 0.06, 1.2), "#6f9440", "chest")
    for x, z, h, t in ((-0.17, 1.02, 0.34, 20), (0.04, 1.08, 0.42, 4), (0.23, 0.98, 0.3, -18)):
        m.add(cone(0.085, h, around=5).rot(-38, t).at(x, 0.2, z), gray(1.15), "chest", **stone)
    rigs.creature_people(m, "smash", heavy=1.6)
    m.export("creatures")


ALL = {"human": human, "goblin": goblin, "mage": mage, "bandit": bandit, "knight": knight, "skeleton": skeleton, "zombie": zombie, "imp": imp, "giant": giant, "golem": golem}
