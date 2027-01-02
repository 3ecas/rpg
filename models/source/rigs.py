"""Skeletons and movement. One set per kind of body, used by every model that has it.

Timing follows the classic rules: a wind-up before a blow, a very fast strike,
then a slower way back. Every creature knows the same names: idle, walk, run,
attack, cast, roar, slam, hit and death. People know many more.
Blows of creatures land at frame 12, when the game deals the damage.
"""
import math

HIT = 12
LINEAR = "LINEAR"


def wave(share, shift=0.0):
    return math.sin(math.tau * (share + shift))


def loop(model, name, frames, pose_at, steps=8):
    """A clip that repeats, from a function of 0 to 1."""
    keys = []
    for i in range(steps + 1):
        keys.append((round(frames * i / steps), pose_at((i % steps) / steps)))
    model.clip(name, keys, True)


def mixed(*poses):
    made = {}
    for pose in poses:
        made.update(pose)
    return made


def other_side(pose):
    """The same pose with left and right exchanged."""
    made = {}
    for bone, p in pose.items():
        name = bone[:-1] + {"L": "R", "R": "L"}[bone[-1]] if bone[-2:] in ("_L", "_R") else bone
        made[name] = (p[0], -p[1], -p[2]) + ((-p[3], p[4], p[5]) if len(p) > 3 else ()) + tuple(p[6:])
    return made


# ---------------------------------------------------------------- two legs


def two_legs(model, hip=0.52, chest=0.72, neck=0.97, shoulder=(0.27, 0.9), elbow=0.7, hand=0.5, leg=0.12, knee=0.29, ankle=0.09, front=0.0):
    model.size = hip / 0.52
    model.bone("root", None, (0, 0, 0)).bone("hips", "root", (0, 0, hip)).bone("chest", "hips", (0, front * 0.5, chest))
    model.bone("head", "chest", (0, front, neck)).bone("jaw", "head", (0, front - 0.05, neck + 0.12))
    model.bone("cape", "chest", (0, 0.14, neck - 0.04)).bone("cape2", "cape", (0, 0.17, (neck + hip) / 2))
    for side, x in (("L", 1), ("R", -1)):
        model.bone("arm_" + side, "chest", (shoulder[0] * x, front * 0.7, shoulder[1]))
        model.bone("fore_" + side, "arm_" + side, (shoulder[0] * 1.1 * x, front * 0.7, elbow))
        model.bone("hand_" + side, "fore_" + side, (shoulder[0] * 1.12 * x, front * 0.7, hand))
        model.bone("leg_" + side, "hips", (leg * x, 0, hip - 0.02))
        model.bone("shin_" + side, "leg_" + side, (leg * x, 0, knee))
        model.bone("foot_" + side, "shin_" + side, (leg * x, 0, ankle))
    return model


# How somebody stands when nothing happens, ready with what is in the right hand.
STAND = {
    "hips": (0, 0, 0, 0, 0, 0), "chest": (2, 0, 0), "head": (0, 0, 0), "jaw": (0, 0, 0), "cape": (4, 0, 0), "cape2": (2, 0, 0),
    "arm_R": (-6, 0, -9), "fore_R": (-30, 0, 0), "hand_R": (0, 0, 0), "arm_L": (-2, 0, 9), "fore_L": (-24, 0, 0), "hand_L": (0, 0, 0),
    "leg_L": (-2, 6, 2), "shin_L": (3, 0, 0), "foot_L": (-1, 0, 0), "leg_R": (2, -6, -2), "shin_R": (3, 0, 0), "foot_R": (-5, 0, 0),
}


def people_moves(model, lean=0.0, heavy=1.0, hunch=0.0):
    """Standing, walking and running. `heavy` makes it slower and wider."""
    k = model.size
    stand = mixed(STAND, {"chest": (2 + hunch, 0, 0), "head": (-hunch * 0.9, 0, 0)})
    model.stand = stand

    def idle(t):
        breath = wave(t, -0.25)
        return mixed(stand, {
            "hips": (0, 0, 0, 0.006 * wave(t) * k, -0.008 * k + 0.008 * k * breath, 0), "chest": (2 + hunch + 1.6 * breath, 2 * wave(t), 0), "head": (-hunch * 0.9 - 1.0 * breath, 5 * wave(t), 0),
            "arm_R": (-6 + 2 * breath, 0, -9 - 1.5 * breath), "fore_R": (-30 - 2 * breath, 0, 0), "arm_L": (-2 + 2 * breath, 0, 9 + 1.5 * breath),
            "cape": (4 + 1.5 * wave(t, 0.1), 0, 0), "cape2": (2 + 2 * wave(t, 0.2), 0, 0)})
    loop(model, "idle", 70, idle)

    def step(t, stride, knee, arm, bob, tilt, swing, cape):
        s, c = wave(t), math.cos(math.tau * t)
        left, right = max(c, 0.0) ** 1.3, max(-c, 0.0) ** 1.3
        return mixed(stand, {
            "hips": (tilt * 0.5, -4 * s, 2.5 * c, 0.012 * c * k, -bob * abs(s) * k + bob * 0.3 * k, 0), "chest": (tilt * 0.6 + hunch + 2, 7 * s, -1.5 * c), "head": (-tilt * 0.7 - hunch * 0.9, -3 * s, 0),
            "leg_L": (-stride * s - knee * 0.25 * left, 0, 1), "shin_L": (knee * left + 4, 0, 0), "foot_L": (-12 * max(s, 0) + 10 * left, 0, 0),
            "leg_R": (stride * s - knee * 0.25 * right, 0, -1), "shin_R": (knee * right + 4, 0, 0), "foot_R": (-12 * max(-s, 0) + 10 * right, 0, 0),
            "arm_L": (arm * s, 0, 8), "fore_L": (-swing - 10 * max(-s, 0), 0, 0), "arm_R": (-arm * 0.8 * s, 0, -9), "fore_R": (-swing - 12 - 10 * max(s, 0), 0, 0),
            "cape": (cape + 4 * abs(s), 0, 3 * c), "cape2": (cape * 0.6 + 5 * abs(c), 0, 4 * s)})
    loop(model, "walk", round(24 * heavy), lambda t: step(t, 27, 42, 24, 0.035, 4 + lean, 18, 10))
    loop(model, "run", round(17 * heavy), lambda t: step(t, 44, 82, 42, 0.055, 15 + lean, 62, 32))


def _blow(kind):
    """Three poses of a blow with the right hand: drawn back, the hit and the follow-through."""
    if kind == "slash":
        return ({"chest": (0, -38, 0), "head": (0, 26, 0), "arm_R": (-82, -78, 0), "fore_R": (-52, 0, 0), "hand_R": (35, 0, 0), "arm_L": (-38, 20, 22), "hips": (0, -12, 0, 0, -0.03, -0.05), "leg_L": (-18, 6, 2), "shin_L": (16, 0, 0), "leg_R": (14, -8, -2), "shin_R": (14, 0, 0)},
                {"chest": (8, 30, 0), "head": (0, -18, 0), "arm_R": (-80, 42, 0), "fore_R": (-6, 0, 0), "hand_R": (80, 0, 0), "arm_L": (16, 0, 26), "hips": (4, 10, 0, 0, -0.05, 0.12), "leg_L": (-34, 6, 2), "shin_L": (26, 0, 0), "leg_R": (26, -8, -2), "shin_R": (10, 0, 0)},
                {"chest": (10, 46, 0), "head": (0, -28, 0), "arm_R": (-62, 74, 0), "fore_R": (-22, 0, 0), "hand_R": (88, 0, 0), "arm_L": (24, 0, 28), "hips": (4, 14, 0, 0, -0.05, 0.12), "leg_L": (-34, 6, 2), "shin_L": (28, 0, 0), "leg_R": (28, -8, -2), "shin_R": (10, 0, 0)})
    if kind == "back":
        return ({"chest": (6, 46, 0), "head": (0, -30, 0), "arm_R": (-72, 72, 0), "fore_R": (-60, 0, 0), "hand_R": (50, 0, 0), "arm_L": (18, 0, 24), "hips": (2, 12, 0, 0, -0.03, 0.0), "leg_L": (-10, 6, 2), "shin_L": (14, 0, 0), "leg_R": (10, -8, -2), "shin_R": (14, 0, 0)},
                {"chest": (8, -18, 0), "head": (0, 12, 0), "arm_R": (-84, -28, 0), "fore_R": (-5, 0, 0), "hand_R": (80, 0, 0), "arm_L": (-30, 10, 24), "hips": (4, -10, 0, 0, -0.05, 0.12), "leg_R": (-32, -6, -2), "shin_R": (26, 0, 0), "leg_L": (26, 8, 2), "shin_L": (10, 0, 0)},
                {"chest": (6, -38, 0), "head": (0, 24, 0), "arm_R": (-76, -72, 0), "fore_R": (-16, 0, 0), "hand_R": (74, 0, 0), "arm_L": (-36, 10, 24), "hips": (4, -14, 0, 0, -0.05, 0.12), "leg_R": (-32, -6, -2), "shin_R": (28, 0, 0), "leg_L": (28, 8, 2), "shin_L": (10, 0, 0)})
    if kind == "stab":
        return ({"chest": (0, -34, 0), "head": (0, 28, 0), "arm_R": (22, -10, -12), "fore_R": (-104, 0, 0), "hand_R": (82, 0, 0), "arm_L": (-62, 10, 12), "fore_L": (-20, 0, 0), "hips": (0, -12, 0, 0, -0.04, -0.07), "leg_L": (-16, 6, 2), "shin_L": (18, 0, 0), "leg_R": (16, -8, -2), "shin_R": (18, 0, 0)},
                {"chest": (14, 26, 0), "head": (-8, -18, 0), "arm_R": (-86, 8, 0), "fore_R": (-2, 0, 0), "hand_R": (88, 0, 0), "arm_L": (30, 0, 18), "fore_L": (-40, 0, 0), "hips": (6, 8, 0, 0, -0.07, 0.2), "leg_L": (-44, 6, 2), "shin_L": (38, 0, 0), "leg_R": (36, -8, -2), "shin_R": (8, 0, 0)},
                {"chest": (16, 28, 0), "head": (-8, -18, 0), "arm_R": (-84, 10, 0), "fore_R": (-4, 0, 0), "hand_R": (88, 0, 0), "arm_L": (32, 0, 18), "fore_L": (-40, 0, 0), "hips": (6, 8, 0, 0, -0.07, 0.21), "leg_L": (-44, 6, 2), "shin_L": (38, 0, 0), "leg_R": (36, -8, -2), "shin_R": (8, 0, 0)})
    # Overhead with both hands.
    return ({"chest": (-20, -6, 0), "head": (8, 4, 0), "arm_R": (-186, 12, 0), "fore_R": (-46, 0, 0), "hand_R": (0, 0, 0), "arm_L": (-180, -14, 0), "fore_L": (-52, 0, 0), "hips": (-5, 0, 0, 0, 0.0, -0.05), "leg_L": (-14, 6, 2), "shin_L": (12, 0, 0), "leg_R": (12, -8, -2), "shin_R": (12, 0, 0)},
            {"chest": (38, 4, 0), "head": (-22, 0, 0), "arm_R": (-82, 16, 0), "fore_R": (-4, 0, 0), "hand_R": (74, 0, 0), "arm_L": (-78, -20, 0), "fore_L": (-10, 0, 0), "hips": (12, 0, 0, 0, -0.12, 0.12), "leg_L": (-46, 6, 2), "shin_L": (52, 0, 0), "leg_R": (16, -8, -2), "shin_R": (34, 0, 0)},
            {"chest": (44, 4, 0), "head": (-24, 0, 0), "arm_R": (-66, 16, 0), "fore_R": (-6, 0, 0), "hand_R": (78, 0, 0), "arm_L": (-62, -20, 0), "fore_L": (-10, 0, 0), "hips": (14, 0, 0, 0, -0.14, 0.12), "leg_L": (-48, 6, 2), "shin_L": (58, 0, 0), "leg_R": (16, -8, -2), "shin_R": (38, 0, 0)})


def _sized(pose, k):
    return {bone: p if len(p) < 4 else p[:3] + tuple(v * k for v in p[3:6]) + tuple(p[6:]) for bone, p in pose.items()}


def blow(model, name, kind, drawn, hit, end):
    """`drawn` and `hit` are the frames of the wind-up and the strike."""
    k = model.size
    back, strike, after = (_sized(pose, k) for pose in _blow(kind))
    keys = [(0, model.stand), (drawn, mixed(model.stand, back), LINEAR), (hit, mixed(model.stand, strike)), (hit + 3, mixed(model.stand, after)), (end, model.stand)]
    model.clip(name, keys)


def _down(model, height=0.13):
    """On the back, arms and legs spread."""
    drop = height * model.size - model.bones["hips"][1].z
    return mixed(model.stand, {"hips": (-88, 0, 4, 0, drop, -0.12 * model.size), "chest": (-3, 0, 0), "head": (-4, 22, 0), "arm_R": (-14, 0, -58), "fore_R": (-22, 0, 0), "arm_L": (-8, 0, 62), "fore_L": (-18, 0, 0),
                               "leg_L": (-12, 10, 12), "shin_L": (26, 0, 0), "leg_R": (2, -10, -12), "shin_R": (6, 0, 0), "cape": (0, 0, 0), "cape2": (0, 0, 0)})


def fall(model):
    k = model.size
    stand = model.stand
    down = _down(model)
    model.clip("hit", [(0, stand), (2, mixed(stand, {"hips": (-6, 0, 0, 0, -0.03 * k, -0.07 * k), "chest": (-20, 14, 0), "head": (14, -10, 0), "arm_R": (-34, 0, -34), "arm_L": (-34, 0, 34), "fore_L": (-50, 0, 0), "fore_R": (-50, 0, 0), "shin_L": (14, 0, 0), "leg_L": (-12, 0, 2)})),
                       (5, mixed(stand, {"hips": (-3, 0, 0, 0, -0.04 * k, -0.05 * k), "chest": (8, 6, 0), "head": (-8, 0, 0), "arm_R": (-10, 0, -20), "arm_L": (-10, 0, 20)})), (12, stand)])
    model.clip("death", [(0, stand), (3, mixed(stand, {"hips": (-8, 0, 0, 0, 0.02 * k, -0.06 * k), "chest": (-26, 10, 0), "head": (-22, 0, 0), "arm_R": (-70, 0, -40), "arm_L": (-70, 0, 40), "shin_L": (20, 0, 0), "shin_R": (20, 0, 0)})),
                         (8, mixed(stand, {"hips": (-30, 0, 2, 0, -0.16 * k, -0.1 * k), "chest": (-10, 6, 0), "head": (10, 8, 0), "arm_R": (-90, 0, -50), "arm_L": (-90, 0, 54), "leg_L": (-50, 6, 6), "shin_L": (70, 0, 0), "leg_R": (-34, -6, -6), "shin_R": (62, 0, 0)}), LINEAR),
                         (14, down), (17, mixed(down, {"chest": (6, 0, 0), "head": (8, 20, 0), "arm_R": (-30, 0, -54), "arm_L": (-24, 0, 58)})), (21, down), (32, down)])


def creature_people(model, attack="slash", lean=0.0, heavy=1.0, hunch=0.0):
    """Everything a creature on two legs does."""
    k = model.size
    people_moves(model, lean, heavy, hunch)
    stand = model.stand
    blow(model, "attack", attack, 8, HIT, 28)
    model.clip("cast", [(0, stand), (8, mixed(stand, {"chest": (-12, 0, 0), "head": (-6, 0, 0), "arm_R": (-52, 10, -14), "fore_R": (-98, 0, 0), "arm_L": (-52, -10, 14), "fore_L": (-98, 0, 0), "hips": (-2, 0, 0, 0, -0.03 * k, -0.06 * k)}), LINEAR),
                        (HIT, mixed(stand, {"chest": (16, 0, 0), "head": (-10, 0, 0), "arm_R": (-88, 8, 0), "fore_R": (-4, 0, 0), "hand_R": (-20, 0, 0), "arm_L": (-88, -8, 0), "fore_L": (-4, 0, 0), "hips": (5, 0, 0, 0, -0.04 * k, 0.1 * k), "leg_L": (-26, 6, 2), "shin_L": (20, 0, 0), "leg_R": (20, -6, -2)})),
                        (17, mixed(stand, {"chest": (14, 0, 0), "head": (-8, 0, 0), "arm_R": (-84, 10, 0), "fore_R": (-8, 0, 0), "arm_L": (-84, -10, 0), "fore_L": (-8, 0, 0), "hips": (5, 0, 0, 0, -0.04 * k, 0.1 * k), "leg_L": (-26, 6, 2), "shin_L": (20, 0, 0), "leg_R": (20, -6, -2)})), (28, stand)])
    wide = {"chest": (-18, 0, 0), "head": (-26, 0, 0), "jaw": (26, 0, 0), "arm_R": (-30, -20, -62), "fore_R": (-58, 0, 0), "arm_L": (-30, 20, 62), "fore_L": (-58, 0, 0), "hips": (-4, 0, 0, 0, -0.06 * k, 0), "leg_L": (-18, 10, 10), "shin_L": (28, 0, 0), "leg_R": (-14, -10, -10), "shin_R": (28, 0, 0)}
    model.clip("roar", [(0, stand), (7, mixed(stand, {"chest": (26, 0, 0), "head": (18, 0, 0), "arm_R": (-40, 20, -6), "fore_R": (-90, 0, 0), "arm_L": (-40, -20, 6), "fore_L": (-90, 0, 0), "hips": (6, 0, 0, 0, -0.1 * k, 0), "leg_L": (-30, 6, 6), "shin_L": (44, 0, 0), "leg_R": (-30, -6, -6), "shin_R": (44, 0, 0)})),
                        (12, mixed(stand, wide)), (16, mixed(stand, wide, {"head": (-30, 5, 0)})), (20, mixed(stand, wide, {"head": (-28, -5, 0)})), (26, mixed(stand, wide)), (38, stand)])
    jump(model, "slam", 14, 20, 40)
    fall(model)


def jump(model, name, high, land, end):
    """Up with both arms raised, then down onto the ground with all weight."""
    k = model.size
    stand = model.stand
    air = {"chest": (-24, 0, 0), "head": (4, 0, 0), "arm_R": (-196, 10, 0), "fore_R": (-30, 0, 0), "arm_L": (-196, -10, 0), "fore_L": (-30, 0, 0), "hips": (-6, 0, 0, 0, 0.42 * k, 0), "leg_L": (-38, 4, 4), "shin_L": (74, 0, 0), "leg_R": (-20, -4, -4), "shin_R": (62, 0, 0), "cape": (40, 0, 0), "cape2": (20, 0, 0)}
    low = {"chest": (46, 0, 0), "head": (-26, 0, 0), "arm_R": (-64, 12, 0), "fore_R": (-4, 0, 0), "hand_R": (70, 0, 0), "arm_L": (-64, -12, 0), "fore_L": (-4, 0, 0), "hips": (14, 0, 0, 0, -0.2 * k, 0.06 * k), "leg_L": (-64, 8, 8), "shin_L": (86, 0, 0), "leg_R": (-34, -8, -8), "shin_R": (80, 0, 0), "cape": (60, 0, 0), "cape2": (20, 0, 0)}
    model.clip(name, [(0, stand), (max(round(high * 0.45), 2), mixed(stand, {"chest": (24, 0, 0), "head": (-10, 0, 0), "arm_R": (20, 0, -14), "arm_L": (20, 0, 14), "hips": (8, 0, 0, 0, -0.14 * k, 0), "leg_L": (-46, 4, 4), "shin_L": (66, 0, 0), "leg_R": (-46, -4, -4), "shin_R": (66, 0, 0)})),
                      (high, mixed(stand, air), LINEAR), (land, mixed(stand, low)), (land + 6, mixed(stand, low, {"chest": (40, 0, 0)})), (end, stand)])


def hero_moves(model):
    """What the player and the people in the villages can do on top of that."""
    k = model.size
    people_moves(model)
    stand = model.stand
    # The player strikes at once, so the wind-up is two frames.
    blow(model, "slash", "slash", 2, 6, 19)
    blow(model, "back", "back", 2, 6, 19)
    blow(model, "stab", "stab", 2, 6, 17)
    blow(model, "smash", "smash", 3, 7, 24)
    draw = {"chest": (0, -62, 0), "head": (0, 56, 0), "arm_L": (-88, 62, 0), "fore_L": (-2, 0, 0), "hand_L": (0, 0, 0), "hips": (0, -14, 0, 0, -0.03 * k, 0), "leg_L": (-20, 10, 4), "shin_L": (14, 0, 0), "leg_R": (16, -24, -4), "shin_R": (12, 0, 0)}
    model.clip("shoot", [(0, mixed(stand, draw, {"arm_R": (-88, 50, 0), "fore_R": (-40, 0, 0)})), (4, mixed(stand, draw, {"arm_R": (-88, -46, 0), "fore_R": (-120, 0, 0)}), LINEAR),
                         (5, mixed(stand, draw, {"chest": (0, -56, 0), "arm_R": (-84, -76, 0), "fore_R": (-84, 0, 0)})), (10, mixed(stand, draw, {"arm_R": (-80, -70, 0), "fore_R": (-80, 0, 0)})), (19, stand)])
    model.clip("cast", [(0, stand), (3, mixed(stand, {"chest": (-10, -22, 0), "head": (0, 18, 0), "arm_L": (-30, -30, 10), "fore_L": (-112, 0, 0), "arm_R": (10, 0, -20), "hips": (0, 0, 0, 0, -0.03 * k, -0.05 * k)}), LINEAR),
                        (6, mixed(stand, {"chest": (12, 34, 0), "head": (-4, -26, 0), "arm_L": (-92, -24, 0), "fore_L": (-3, 0, 0), "hand_L": (-50, 0, 0), "arm_R": (24, 0, -24), "hips": (4, 6, 0, 0, -0.04 * k, 0.1 * k), "leg_L": (-28, 6, 2), "shin_L": (22, 0, 0), "leg_R": (22, -6, -2)})),
                        (11, mixed(stand, {"chest": (11, 32, 0), "head": (-4, -24, 0), "arm_L": (-90, -22, 0), "fore_L": (-6, 0, 0), "hand_L": (-44, 0, 0), "arm_R": (22, 0, -24), "hips": (4, 6, 0, 0, -0.04 * k, 0.1 * k), "leg_L": (-28, 6, 2), "shin_L": (22, 0, 0), "leg_R": (22, -6, -2)})), (20, stand)])
    up = {"chest": (-14, 0, 0), "head": (-22, 0, 0), "arm_L": (-164, 0, 22), "fore_L": (-10, 0, 0), "arm_R": (-164, 0, -22), "fore_R": (-10, 0, 0), "hips": (-2, 0, 0, 0, 0.03 * k, 0), "foot_L": (26, 0, 0), "foot_R": (26, 0, 0), "cape": (22, 0, 0), "cape2": (14, 0, 0)}
    model.clip("raise", [(0, stand), (3, mixed(stand, {"chest": (16, 0, 0), "head": (10, 0, 0), "arm_L": (-40, -20, 4), "fore_L": (-100, 0, 0), "arm_R": (-40, 20, -4), "fore_R": (-100, 0, 0), "hips": (4, 0, 0, 0, -0.09 * k, 0), "leg_L": (-28, 4, 4), "shin_L": (40, 0, 0), "leg_R": (-28, -4, -4), "shin_R": (40, 0, 0)})),
                         (8, mixed(stand, up)), (15, mixed(stand, up, {"chest": (-16, 0, 0)})), (25, stand)])
    jump(model, "slam", 5, 9, 24)
    jump(model, "leap", 7, 13, 27)
    spun = {"arm_R": (-84, -40, 0), "fore_R": (-4, 0, 0), "hand_R": (80, 0, 0), "arm_L": (-60, 30, 30), "fore_L": (-20, 0, 0), "chest": (10, 0, 0), "leg_L": (-16, 10, 12), "shin_L": (26, 0, 0), "leg_R": (-10, -10, -12), "shin_R": (26, 0, 0), "cape": (58, 0, 0), "cape2": (20, 0, 0)}
    model.clip("spin", [(0, mixed(stand, spun, {"hips": (0, 0, 0, 0, -0.06 * k, 0)}), LINEAR)] + [(3 * i, mixed(stand, spun, {"hips": (0, -120 * i, 0, 0, -0.06 * k, 0)}), LINEAR) for i in range(1, 5)]
               + [(15, mixed(stand, spun, {"hips": (0, -660, 0, 0, -0.07 * k, 0)})), (22, mixed(stand, {"hips": (0, -720, 0, 0, 0, 0)}))])
    ball = {"chest": (48, 0, 0), "head": (38, 0, 0), "arm_L": (-62, -12, 8), "fore_L": (-96, 0, 0), "arm_R": (-62, 12, -8), "fore_R": (-96, 0, 0), "leg_L": (-104, 0, 0), "shin_L": (122, 0, 0), "leg_R": (-96, 0, 0), "shin_R": (118, 0, 0), "cape": (30, 0, 0)}
    model.clip("roll", [(0, mixed(stand, {"hips": (20, 0, 0, 0, -0.08 * k, 0)}), LINEAR), (3, mixed(stand, ball, {"hips": (110, 0, 0, 0, -0.14 * k, 0)}), LINEAR), (7, mixed(stand, ball, {"hips": (255, 0, 0, 0, -0.2 * k, 0)}), LINEAR),
                        (10, mixed(stand, {"hips": (350, 0, 0, 0, -0.16 * k, 0), "leg_L": (-60, 0, 0), "shin_L": (80, 0, 0), "leg_R": (-30, 0, 0), "shin_R": (60, 0, 0), "chest": (22, 0, 0)})), (16, mixed(stand, {"hips": (360, 0, 0, 0, 0, 0)}))])
    model.clip("throw", [(0, stand), (3, mixed(stand, {"chest": (-8, 30, 0), "head": (0, -24, 0), "arm_L": (-150, 30, 20), "fore_L": (-88, 0, 0), "arm_R": (-20, 0, -14)}), LINEAR),
                         (6, mixed(stand, {"chest": (20, -26, 0), "head": (-10, 18, 0), "arm_L": (-76, -14, 0), "fore_L": (-6, 0, 0), "hips": (4, 0, 0, 0, -0.03 * k, 0.08 * k), "leg_R": (-26, -6, -2), "shin_R": (20, 0, 0), "leg_L": (20, 6, 2)})),
                         (9, mixed(stand, {"chest": (24, -32, 0), "head": (-10, 20, 0), "arm_L": (-40, -30, 0), "fore_L": (-14, 0, 0), "hips": (4, 0, 0, 0, -0.03 * k, 0.08 * k), "leg_R": (-26, -6, -2), "shin_R": (20, 0, 0), "leg_L": (20, 6, 2)})), (18, stand)])
    sip = {"arm_L": (-66, -26, 10), "fore_L": (-118, 0, 0), "hand_L": (-30, 0, 0), "head": (-20, 0, 0), "chest": (-8, 0, 0)}
    model.clip("drink", [(0, stand), (5, mixed(stand, sip, {"head": (-8, 0, 0)})), (9, mixed(stand, sip)), (17, mixed(stand, sip, {"head": (-26, 0, 0), "hand_L": (-50, 0, 0)})), (26, stand)])
    # Gathering: every beat lands at frame 0, twice a second.
    hit, back = {"chest": (22, 26, 0), "head": (-6, -18, 0), "arm_R": (-72, 30, 0), "fore_R": (-8, 0, 0), "hand_R": (82, 0, 0), "arm_L": (-66, -16, 0), "fore_L": (-34, 0, 0), "hips": (4, 6, 0, 0, -0.05 * k, 0.03 * k)}, \
        {"chest": (2, -36, 0), "head": (0, 30, 0), "arm_R": (-96, -58, 0), "fore_R": (-64, 0, 0), "hand_R": (30, 0, 0), "arm_L": (-80, -46, 0), "fore_L": (-60, 0, 0), "hips": (0, -8, 0, 0, -0.02 * k, -0.03 * k)}
    legs = {"leg_L": (-24, 6, 6), "shin_L": (22, 0, 0), "leg_R": (16, -8, -6), "shin_R": (14, 0, 0)}
    model.clip("chop", [(0, mixed(stand, legs, hit)), (2, mixed(stand, legs, hit, {"chest": (18, 22, 0)})), (10, mixed(stand, legs, back), LINEAR), (15, mixed(stand, legs, hit))], True)
    hit, back = {"chest": (36, 0, 0), "head": (-18, 0, 0), "arm_R": (-78, 16, 0), "fore_R": (-6, 0, 0), "hand_R": (68, 0, 0), "arm_L": (-74, -20, 0), "fore_L": (-14, 0, 0), "hips": (10, 0, 0, 0, -0.1 * k, 0.05 * k)}, \
        {"chest": (-16, 0, 0), "head": (6, 0, 0), "arm_R": (-178, 12, 0), "fore_R": (-52, 0, 0), "hand_R": (10, 0, 0), "arm_L": (-172, -14, 0), "fore_L": (-58, 0, 0), "hips": (-3, 0, 0, 0, -0.01 * k, -0.02 * k)}
    model.clip("mine", [(0, mixed(stand, legs, hit)), (2, mixed(stand, legs, hit, {"chest": (32, 0, 0), "arm_R": (-84, 16, 0), "arm_L": (-80, -20, 0)})), (10, mixed(stand, legs, back), LINEAR), (15, mixed(stand, legs, hit))], True)
    kneel = {"hips": (12, 0, 0, 0, -0.24 * k, 0), "chest": (30, 0, 0), "head": (-8, 0, 0), "leg_L": (-92, 6, 8), "shin_L": (96, 0, 0), "foot_L": (-14, 0, 0), "leg_R": (-8, -6, -4), "shin_R": (104, 0, 0), "foot_R": (40, 0, 0), "cape": (-20, 0, 0), "cape2": (-10, 0, 0)}
    model.clip("pick", [(0, mixed(stand, kneel, {"arm_R": (-52, 12, 0), "fore_R": (-34, 0, 0), "arm_L": (-76, -12, 0), "fore_L": (-12, 0, 0)})), (8, mixed(stand, kneel, {"chest": (34, 8, 0), "arm_R": (-78, 14, 0), "fore_R": (-10, 0, 0), "arm_L": (-50, -12, 0), "fore_L": (-44, 0, 0)})),
                        (15, mixed(stand, kneel, {"arm_R": (-52, 12, 0), "fore_R": (-34, 0, 0), "arm_L": (-76, -12, 0), "fore_L": (-12, 0, 0)}))], True)
    fall(model)
    down = _down(model)
    drop = model.bones["hips"][1].z
    model.clip("wake", [(0, down), (18, down), (26, mixed(down, {"head": (14, -16, 0), "arm_R": (-30, 0, -40)})), (38, mixed(stand, {"hips": (-34, 0, 0, 0, 0.14 * k - drop, -0.06 * k), "chest": (30, 0, 0), "head": (16, 0, 0), "arm_R": (38, 0, -22), "fore_R": (-10, 0, 0), "arm_L": (-30, -20, 10), "fore_L": (-96, 0, 0), "leg_L": (-50, 6, 6), "shin_L": (20, 0, 0), "leg_R": (-50, -6, -6), "shin_R": (24, 0, 0)})),
                        (44, mixed(stand, {"hips": (-30, 0, 0, 0, 0.15 * k - drop, -0.06 * k), "chest": (28, 0, 0), "head": (4, 20, 0), "arm_R": (38, 0, -22), "fore_R": (-10, 0, 0), "arm_L": (-30, -20, 10), "fore_L": (-96, 0, 0), "leg_L": (-54, 6, 6), "shin_L": (24, 0, 0), "leg_R": (-54, -6, -6), "shin_R": (28, 0, 0)})),
                        (54, mixed(stand, kneel)), (66, stand)])
    model.clip("cheer", [(0, stand), (4, mixed(stand, {"hips": (4, 0, 0, 0, -0.1 * k, 0), "leg_L": (-34, 4, 4), "shin_L": (50, 0, 0), "leg_R": (-34, -4, -4), "shin_R": (50, 0, 0), "chest": (18, 0, 0)})),
                         (9, mixed(stand, up, {"hips": (0, 0, 0, 0, 0.3 * k, 0), "leg_L": (-10, 0, 8), "shin_L": (40, 0, 0), "shin_R": (30, 0, 0)})), (14, mixed(stand, {"hips": (0, 0, 0, 0, -0.06 * k, 0), "arm_R": (-170, 0, -14), "fore_R": (-16, 0, 0), "chest": (-6, 0, 0), "head": (-14, 0, 0), "shin_L": (20, 0, 0), "leg_L": (-12, 0, 4), "shin_R": (20, 0, 0), "leg_R": (-12, 0, -4)})),
                         (26, mixed(stand, {"arm_R": (-172, 0, -12), "fore_R": (-12, 0, 0), "chest": (-6, 0, 0), "head": (-14, 0, 0)})), (38, stand)])

    def talk(t):
        return mixed(stand, {"head": (2 * wave(t * 2), 8 * wave(t), 3 * wave(t, 0.2)), "chest": (2, 5 * wave(t, 0.1), 0), "arm_R": (-28 - 14 * wave(t), 12, -10), "fore_R": (-72 - 18 * wave(t, 0.15), 0, 0), "arm_L": (-16 - 12 * wave(t, 0.5), -8, 10), "fore_L": (-56 - 16 * wave(t, 0.6), 0, 0), "hips": (0, 0, 0, 0.008 * wave(t), 0, 0)})
    loop(model, "talk", 76, talk)
    model.clip("wave", [(0, stand)] + [(8 + i * 5, mixed(stand, {"arm_L": (-168, 0, 26 + (12 if i % 2 else -8)), "fore_L": (-14, 0, 22 if i % 2 else -18), "head": (-4, 0, 5), "chest": (0, 0, -3)})) for i in range(5)] + [(40, stand)])


# ---------------------------------------------------------------- four legs


def four_legs(model, high=0.5, front=-0.3, back=0.3, wide=0.14, knee=0.27, neck=None, head=None, tail=None, tail2=None, wing=None):
    """`neck`, `head` and `tail` are (y, z)."""
    model.size = high / 0.5
    model.high = high
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, high))
    neck = neck or (front - 0.1, high + 0.08)
    head = head or (front - 0.28, high + 0.2)
    tail = tail or (back + 0.1, high + 0.05)
    tail2 = tail2 or (tail[0] + 0.2, tail[1])
    model.bone("neck", "body", (0, neck[0], neck[1])).bone("head", "neck", (0, head[0], head[1])).bone("jaw", "head", (0, head[0], head[1] - 0.05))
    model.bone("tail", "body", (0, tail[0], tail[1])).bone("tail2", "tail", (0, tail2[0], tail2[1]))
    for side, x in (("L", 1), ("R", -1)):
        for end, y in (("F", front), ("B", back)):
            model.bone("leg_" + end + side, "body", (wide * x, y, high - 0.03 * model.size))
            model.bone("shin_" + end + side, "leg_" + end + side, (wide * x, y, knee))
        if wing is not None:
            model.bone("wing_" + side, "body", (wing[0] * x, wing[1], wing[2]))
            model.bone("tip_" + side, "wing_" + side, ((wing[0] + wing[3]) * x, wing[1], wing[2]))
    return model


LEGS4 = ("FL", "FR", "BL", "BR")


def four_leg_moves(model, attack="bite", stride=1.0, heavy=1.0, tail_up=0.0, hop=False, sprawl=0.0):
    k = model.size
    high = model.high
    winged = "wing_L" in model.bones

    def wings(lift, fold=0.0, tip=0.0):
        return {"wing_L": (0, fold, lift), "wing_R": (0, -fold, -lift), "tip_L": (0, fold * 0.6, tip), "tip_R": (0, -fold * 0.6, -tip)} if winged else {}

    base = {"body": (0, 0, 0, 0, 0, 0), "neck": (0, 0, 0), "head": (0, 0, 0), "jaw": (0, 0, 0), "tail": (tail_up, 0, 0), "tail2": (tail_up * 0.5, 0, 0)}
    for leg in LEGS4:
        base["leg_" + leg] = (0, 0, 0)
        base["shin_" + leg] = (0, 0, 0)
    base = mixed(base, wings(38, 62, -70))
    model.stand = base

    def idle(t):
        b = wave(t, -0.25)
        return mixed(base, {"body": (0.8 * b, 0, 0, 0, 0.007 * k * b, 0), "neck": (2 * b, 7 * wave(t), 0), "head": (-2 * b, 6 * wave(t, 0.06), 0), "jaw": (2 + 2 * b, 0, 0),
                            "tail": (tail_up + 3 * b, 14 * wave(t * 2), 0), "tail2": (tail_up * 0.5, 16 * wave(t * 2, -0.1), 0)}, wings(38 + 4 * b, 62, -70))
    loop(model, "idle", 76, idle, 12)

    def eat(t):
        nod = 6 * wave(t * 3)
        return mixed(base, {"body": (5, 0, 0, 0, -0.03 * k, 0), "neck": (58 + nod, 4 * wave(t), 0), "head": (14 - nod * 0.5, 0, 0), "jaw": (8 + 8 * wave(t * 6), 0, 0), "tail": (tail_up, 16 * wave(t * 2), 0), "tail2": (0, 18 * wave(t * 2, -0.1), 0),
                            "leg_FL": (6, 0, 0), "leg_FR": (-10, 0, 0), "shin_FR": (4, 0, 0)}, wings(36, 62, -70))
    loop(model, "eat", 90, eat, 24)

    def legs_at(phases, reach, bend):
        pose = {}
        for leg, shift in phases.items():
            s, c = wave(shift), math.cos(math.tau * shift)
            lift = max(c, 0.0) ** 1.2
            # Front knees fold back, and back legs fold at the heel.
            turn = sprawl * s * (1 if leg[1] == "L" else -1)
            pose["leg_" + leg] = (-reach * s * (1.0 - min(sprawl / 40.0, 0.8)) - bend * 0.3 * lift * (1 if leg[0] == "F" else -0.1), turn, sprawl * 0.5 * lift * (1 if leg[1] == "L" else -1))
            pose["shin_" + leg] = (bend * lift if leg[0] == "F" else bend * 0.9 * lift, 0, 0)
        return pose

    def walk(t):
        phases = {"FL": t, "BR": t + 0.06, "FR": t + 0.5, "BL": t + 0.56}
        return mixed(base, legs_at(phases, 25 * stride, 42), {"body": (1.2 * wave(t * 2), 2.5 * sprawl / 20.0 * wave(t) + 1.5 * wave(t), 1.6 * wave(t, 0.25), 0, 0.014 * k * wave(t * 2, 0.1), 0), "neck": (4 * wave(t * 2, 0.2), 0, 0), "head": (-3 * wave(t * 2, 0.2), 0, 0),
                            "tail": (tail_up, 14 * wave(t), 0), "tail2": (tail_up * 0.5, 16 * wave(t, -0.12), 0)}, wings(38, 62, -70))

    def run(t):
        phases = {"BL": t, "BR": t + 0.1, "FL": t + 0.46, "FR": t + 0.56}
        if sprawl > 0.0:
            phases = {"FL": t, "BR": t, "FR": t + 0.5, "BL": t + 0.5}
        pitch = (4 if sprawl > 0.0 else 9) * wave(t, 0.1)
        return mixed(base, legs_at(phases, 44 * stride, 66), {"body": (pitch, 3 * sprawl / 20.0 * wave(t), 0, 0, 0.05 * k * (0.4 if sprawl > 0.0 else 1.0) * wave(t, 0.35), 0), "neck": (-pitch * 0.7 + 4, 0, 0), "head": (-pitch * 0.3, 0, 0), "jaw": (9, 0, 0),
                            "tail": (tail_up * 0.4 - 12 + 8 * wave(t, 0.3), 0, 0), "tail2": (-6 + 10 * wave(t, 0.15), 0, 0)}, wings(38 + 8 * wave(t), 62, -70))

    def bound(t, far):
        """Rabbits and toads jump."""
        up = max(math.sin(math.pi * min(t / 0.7, 1.0)), 0.0)
        push = math.sin(math.tau * min(t / 0.7, 1.0))
        return mixed(base, {"body": (-16 * push * far, 0, 0, 0, 0.3 * k * up * far, 0), "neck": (10 * push, 0, 0), "head": (4 * push, 0, 0), "leg_BL": (58 * up * far, 0, 0), "leg_BR": (58 * up * far, 0, 0), "shin_BL": (-20 * up, 0, 0), "shin_BR": (-20 * up, 0, 0),
                            "leg_FL": (-34 * up * far, 0, 0), "leg_FR": (-34 * up * far, 0, 0), "tail": (tail_up - 14 * up, 0, 0)})
    if hop:
        loop(model, "walk", round(20 * heavy), lambda t: bound(t, 0.6), 10)
        loop(model, "run", round(13 * heavy), lambda t: bound(t, 1.0), 10)
    else:
        loop(model, "walk", round(24 * heavy), walk, 12)
        loop(model, "run", round(14 * heavy), run, 12)

    bent = {"leg_BL": (-24, 0, 0), "shin_BL": (34, 0, 0), "leg_BR": (-24, 0, 0), "shin_BR": (34, 0, 0), "leg_FL": (-22, 0, 0), "shin_FL": (36, 0, 0), "leg_FR": (-22, 0, 0), "shin_FR": (36, 0, 0)}
    away = {"leg_BL": (38, 0, 0), "shin_BL": (10, 0, 0), "leg_BR": (38, 0, 0), "shin_BR": (10, 0, 0), "leg_FL": (-50, 0, 0), "shin_FL": (20, 0, 0), "leg_FR": (-44, 0, 0), "shin_FR": (20, 0, 0)}
    if attack == "butt":
        drawn, hit = {"body": (-3, 0, 0, 0, -0.04 * k, -0.18 * k), "neck": (20, 0, 0), "head": (26, 0, 0)}, {"body": (8, 0, 0, 0, 0.02 * k, 0.34 * k), "neck": (18, 0, 0), "head": (20, 0, 0)}
        end = {"body": (4, 0, 0, 0, 0.0, 0.28 * k), "neck": (-22, 0, 0), "head": (-14, 0, 0)}
    else:
        drawn, hit = {"body": (-2, 0, 0, 0, -0.08 * k, -0.18 * k), "neck": (14, 0, 0), "head": (-14, 0, 0), "jaw": (10, 0, 0)}, {"body": (-10, 0, 0, 0, 0.08 * k, 0.34 * k), "neck": (-8, 0, 0), "head": (8, 0, 0), "jaw": (38, 0, 0)}
        end = {"body": (4, 0, 0, 0, 0.0, 0.3 * k), "neck": (14, 8, 0), "head": (6, 10, 8), "jaw": (0, 0, 0)}
    model.clip("attack", [(0, base), (8, mixed(base, bent, drawn), LINEAR), (HIT - 1, mixed(base, away, hit)), (HIT + 2, mixed(base, {"leg_FL": (-14, 0, 0), "leg_FR": (-8, 0, 0)}, end)), (28, base)])
    howl = {"body": (-6, 0, 0, 0, -0.02 * k, 0), "neck": (-30, 0, 0), "head": (-24, 0, 0), "jaw": (30, 0, 0), "tail": (tail_up - 14, 0, 0)}
    model.clip("roar", [(0, base), (7, mixed(base, {"neck": (26, 0, 0), "head": (14, 0, 0), "body": (4, 0, 0, 0, -0.05 * k, 0)})), (12, mixed(base, howl, wings(28, 0, 14))), (17, mixed(base, howl, {"head": (-28, 7, 0)}, wings(-14, 0, -12))), (22, mixed(base, howl, {"head": (-26, -7, 0)}, wings(28, 0, 14))), (28, mixed(base, howl, wings(-10, 0, -10))), (38, base)])
    model.clip("cast", [(0, base), (8, mixed(base, {"neck": (-26, 0, 0), "head": (-10, 0, 0), "body": (-5, 0, 0, 0, 0, -0.08 * k)}), LINEAR), (HIT, mixed(base, {"neck": (14, 0, 0), "head": (-6, 0, 0), "jaw": (36, 0, 0), "body": (4, 0, 0, 0, -0.02 * k, 0.1 * k)})), (18, mixed(base, {"neck": (12, 0, 0), "head": (-5, 0, 0), "jaw": (32, 0, 0), "body": (4, 0, 0, 0, -0.02 * k, 0.1 * k)})), (28, base)])
    rear = {"body": (-44, 0, 0, 0, 0.26 * k, -0.06 * k), "neck": (12, 0, 0), "head": (20, 0, 0), "jaw": (20, 0, 0), "leg_BL": (44, 0, 0), "leg_BR": (44, 0, 0), "leg_FL": (-34, 0, 0), "shin_FL": (62, 0, 0), "leg_FR": (-20, 0, 0), "shin_FR": (54, 0, 0)}
    model.clip("slam", [(0, base), (6, mixed(base, bent, {"body": (4, 0, 0, 0, -0.08 * k, 0)})), (14, mixed(base, rear, wings(44, 0, 20)), LINEAR), (20, mixed(base, bent, {"body": (6, 0, 0, 0, -0.1 * k, 0.05 * k), "neck": (20, 0, 0)}, wings(-20, 0, -14))), (27, mixed(base, {"body": (3, 0, 0, 0, -0.04 * k, 0)})), (40, base)])
    model.clip("hit", [(0, base), (2, mixed(base, {"body": (-5, 0, 7, 0, -0.03 * k, -0.08 * k), "neck": (-18, 14, 0), "head": (-8, 10, 0), "jaw": (20, 0, 0), "leg_FL": (-10, 0, 0)})), (5, mixed(base, {"body": (2, 0, -3, 0, -0.03 * k, -0.05 * k), "neck": (10, -4, 0)})), (12, base)])
    side = {"body": (0, 0, 88, 0, 0.17 * k - high, 0), "neck": (-4, 0, 0), "head": (-10, 0, 0), "jaw": (16, 0, 0), "leg_FL": (-16, 0, 0), "leg_FR": (-4, 0, 0), "leg_BL": (16, 0, 0), "leg_BR": (4, 0, 0), "tail": (0, 0, 0)}
    model.clip("death", [(0, base), (4, mixed(base, bent, {"body": (-6, 0, -8, 0, 0.0, -0.05 * k), "neck": (-30, 0, 0), "jaw": (26, 0, 0)}), LINEAR), (11, mixed(base, side, wings(20, 20, 0))), (14, mixed(base, side, {"body": (0, 0, 80, 0, 0.21 * k - high, 0), "neck": (10, 0, 0)}, wings(10, 20, 0))), (18, mixed(base, side, wings(4, 20, 0))), (32, mixed(base, side, wings(4, 20, 0)))])


# ---------------------------------------------------------------- wings


def winged(model, high=1.0, wing=(0.1, 0.0, 0.05), span=0.35, legs=False, tail=0.2):
    """A body in the air with two wings in two parts."""
    model.size = 1.0
    model.high = high
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, high)).bone("head", "body", (0, -0.14, high + 0.08)).bone("jaw", "head", (0, -0.18, high + 0.06))
    model.bone("tail", "body", (0, tail, high))
    for side, x in (("L", 1), ("R", -1)):
        model.bone("wing_" + side, "body", (wing[0] * x, wing[1], high + wing[2]))
        model.bone("tip_" + side, "wing_" + side, ((wing[0] + span) * x, wing[1], high + wing[2]))
        model.bone("leg_" + side, "body", (0.06 * x, 0.02, high - 0.1))
    return model


def winged_moves(model, beat=16, lift=40, stands=0.0):
    """`stands` is how far down the ground is for those that land, such as birds."""
    def flap(t, strong, tilt=0.0):
        s = wave(t)
        return {"body": (tilt, 0, 0, 0, -0.05 * s * strong, 0), "head": (-tilt * 0.7, 0, 0), "wing_L": (0, 0, lift * strong * s + 6), "wing_R": (0, 0, -lift * strong * s - 6), "tip_L": (0, 0, lift * 0.8 * strong * wave(t, -0.14)), "tip_R": (0, 0, -lift * 0.8 * strong * wave(t, -0.14)),
                "tail": (6 * s, 0, 0), "jaw": (0, 0, 0), "leg_L": (30, 0, 0), "leg_R": (30, 0, 0)}
    if stands > 0.0:
        folded = {"wing_L": (0, 84, -8), "wing_R": (0, -84, 8), "tip_L": (0, 74, 0), "tip_R": (0, -74, 0), "jaw": (0, 0, 0), "leg_L": (0, 0, 0), "leg_R": (0, 0, 0), "tail": (0, 0, 0), "head": (0, 0, 0), "body": (0, 0, 0, 0, -stands, 0)}
        ground = mixed(folded)
        loop(model, "idle", 80, lambda t: mixed(folded, {"head": (4 * wave(t * 2), 24 * wave(t) * (1 if t < 0.5 else 0.5), 0), "tail": (6 * wave(t * 2), 0, 0), "body": (2 * wave(t), 0, 0, 0, -stands + 0.006 * wave(t), 0)}), 12)
        loop(model, "eat", 60, lambda t: mixed(folded, {"body": (28 + 8 * wave(t * 3), 0, 0, 0, -stands, 0), "head": (34 + 20 * wave(t * 3), 0, 0), "jaw": (10 * max(wave(t * 6), 0), 0, 0), "leg_L": (-28 - 8 * wave(t * 3), 0, 0), "leg_R": (-28 - 8 * wave(t * 3), 0, 0)}), 24)
        loop(model, "walk", 16, lambda t: mixed(folded, {"body": (5, 0, 4 * wave(t), 0, -stands + 0.02 * abs(wave(t)), 0), "head": (-8 + 10 * wave(t * 2), 0, 0), "leg_L": (-34 * wave(t) - 5, 0, 0), "leg_R": (34 * wave(t) - 5, 0, 0)}))
    else:
        ground = flap(0.0, 0.6)
        loop(model, "idle", beat, lambda t: flap(t, 0.75))
        loop(model, "walk", beat, lambda t: flap(t, 0.9, 10))
    loop(model, "run", max(round(beat * 0.7), 8), lambda t: flap(t, 1.1, 20))
    high, low = {"wing_L": (0, 30, 62), "wing_R": (0, -30, -62), "tip_L": (0, 0, 20), "tip_R": (0, 0, -20)}, {"wing_L": (0, 20, -40), "wing_R": (0, -20, 40), "tip_L": (0, 0, -24), "tip_R": (0, 0, 24)}
    air = flap(0.0, 0.6)
    model.clip("attack", [(0, ground), (8, mixed(air, high, {"body": (-26, 0, 0, 0, 0.16, -0.18), "head": (16, 0, 0)}), LINEAR), (HIT, mixed(air, low, {"body": (34, 0, 0, 0, -0.16, 0.4), "head": (-20, 0, 0), "jaw": (34, 0, 0), "leg_L": (-50, 0, 0), "leg_R": (-50, 0, 0)})), (17, mixed(air, high, {"body": (-8, 0, 0, 0, -0.02, 0.2)})), (28, ground)])
    model.clip("cast", [(0, ground), (8, mixed(air, high, {"body": (-22, 0, 0, 0, 0.1, -0.1)}), LINEAR), (HIT, mixed(air, low, {"body": (10, 0, 0, 0, 0.02, 0.12), "jaw": (34, 0, 0)})), (18, mixed(air, high, {"body": (0, 0, 0, 0, 0.0, 0.04)})), (28, ground)])
    model.clip("roar", [(0, ground)] + [(6 + i * 5, mixed(air, high if i % 2 == 0 else low, {"body": (-24, 0, 0, 0, 0.14, 0), "head": (-10, 0, 0), "jaw": (30, 0, 0)})) for i in range(5)] + [(38, ground)])
    model.clip("slam", [(0, ground), (14, mixed(air, high, {"body": (-20, 0, 0, 0, 0.5, 0)}), LINEAR), (20, mixed(air, low, {"body": (10, 0, 0, 0, -0.3, 0)})), (28, mixed(air, high)), (40, ground)])
    model.clip("hit", [(0, ground), (2, mixed(ground, high, {"body": (-26, 0, 14, 0, -stands, -0.12), "jaw": (26, 0, 0)})), (6, mixed(ground, {"body": (10, 0, -6, 0, -stands, -0.06)})), (12, ground)])
    flat = {"body": (0, 20, 168, 0, 0.1 - model.high, 0), "wing_L": (0, 10, -12), "wing_R": (0, -10, 12), "tip_L": (0, 0, -6), "tip_R": (0, 0, 6), "jaw": (22, 0, 0), "head": (-16, 0, 0), "leg_L": (10, 0, 0), "leg_R": (-14, 0, 0)}
    model.clip("death", [(0, ground), (3, mixed(air, high, {"body": (-30, 0, 20, 0, 0.06 - stands, -0.06)}), LINEAR), (12, mixed(air, flat)), (15, mixed(air, flat, {"body": (0, 20, 160, 0, 0.17 - model.high, 0), "wing_L": (0, 10, 10), "wing_R": (0, -10, -10)})), (19, mixed(air, flat)), (32, mixed(air, flat))])


# ---------------------------------------------------------------- many legs


def many_legs(model, high=0.3, feet=(), pincers=None, tail=None, head=(-0.2, 0.3)):
    """`feet` is a list of (x, y, angle) for one side, from front to back."""
    model.size = 1.0
    model.high = high
    model.feet = len(feet)
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, high)).bone("head", "body", (0, head[0], head[1])).bone("jaw", "head", (0, head[0] - 0.08, head[1] - 0.04)).bone("rear", "body", (0, 0.1, high))
    for i, (x, y) in enumerate(feet):
        for side, s in (("L", 1), ("R", -1)):
            model.bone("leg%d_%s" % (i, side), "body", (x * s, y, high))
    if pincers is not None:
        for side, s in (("L", 1), ("R", -1)):
            model.bone("arm_" + side, "body", (pincers[0] * s, pincers[1], pincers[2]))
            model.bone("claw_" + side, "arm_" + side, (pincers[3] * s, pincers[4], pincers[5]))
    if tail is not None:
        parent = "body"
        for i, (y, z) in enumerate(tail):
            model.bone("tail%d" % i, parent, (0, y, z))
            parent = "tail%d" % i
    return model


def many_leg_moves(model, attack="bite"):
    has_arms = "arm_L" in model.bones
    tails = [b for b in model.order if b.startswith("tail")]
    high = model.high
    base = {bone: (0, 0, 0) for bone in model.order}
    base["body"] = (0, 0, 0, 0, 0, 0)
    model.stand = base

    def legs_at(t, swing, lift):
        pose = {}
        for i in range(model.feet):
            for side, s in (("L", 1), ("R", -1)):
                shift = t + (0.5 if (i + (s > 0)) % 2 else 0.0) + i * 0.04
                up = max(math.cos(math.tau * shift), 0.0)
                pose["leg%d_%s" % (i, side)] = (0, -swing * wave(shift) * s, lift * up * s)
        return pose

    def arms_at(t, far):
        return {"arm_L": (0, -far * wave(t), 3 * wave(t * 2)), "arm_R": (0, -far * wave(t, 0.3), -3 * wave(t * 2, 0.3)), "claw_L": (0, 10 + 10 * wave(t * 2), 0), "claw_R": (0, -10 - 10 * wave(t * 2, 0.4), 0)} if has_arms else {}

    def tail_at(t, far):
        return {bone: (far * wave(t, -0.1 * i), far * 0.7 * wave(t, 0.25 - 0.1 * i), 0) for i, bone in enumerate(tails)}
    loop(model, "idle", 70, lambda t: mixed(base, {"body": (1 * wave(t), 0, 0, 0, 0.012 * wave(t), 0), "rear": (3 * wave(t, 0.1), 0, 0), "head": (3 * wave(t), 5 * wave(t, 0.3), 0), "jaw": (6 * wave(t * 3), 0, 0)}, arms_at(t, 5), tail_at(t, 4)), 12)
    loop(model, "walk", 18, lambda t: mixed(base, legs_at(t, 20, 20), {"body": (0, 2 * wave(t), 1.5 * wave(t), 0, 0.01 * wave(t * 2), 0), "rear": (3 * wave(t * 2), 0, 0)}, arms_at(t, 8), tail_at(t, 5)), 12)
    loop(model, "run", 10, lambda t: mixed(base, legs_at(t, 30, 26), {"body": (-3, 3 * wave(t), 2 * wave(t), 0, 0.02 * wave(t * 2), 0), "rear": (5 * wave(t * 2), 0, 0)}, arms_at(t, 12), tail_at(t, 7)), 10)
    front = {"leg0_L": (0, -18, 46), "leg0_R": (0, 18, -46)}
    grab_wide = {"arm_L": (0, 34, 12), "arm_R": (0, -34, -12), "claw_L": (0, 34, 0), "claw_R": (0, -34, 0)} if has_arms else {}
    grab_shut = {"arm_L": (0, -36, 0), "arm_R": (0, 36, 0), "claw_L": (0, -12, 0), "claw_R": (0, 12, 0)} if has_arms else {}
    if attack == "sting" and tails:
        cocked = {bone: (-10, 0, 0) for bone in tails}
        struck = {bone: (30, 0, 0) for bone in tails}
        drawn, hit = mixed(grab_wide, cocked, {"body": (-8, 0, 0, 0, 0.02, -0.12)}), mixed(grab_shut, struck, {"body": (12, 0, 0, 0, 0.0, 0.16)})
    else:
        drawn, hit = mixed(front, grab_wide, {"body": (-24, 0, 0, 0, 0.1, -0.14), "jaw": (-14, 0, 0)}), mixed(grab_shut, {"body": (10, 0, 0, 0, -0.02, 0.3), "jaw": (20, 0, 0), "leg0_L": (0, 24, 10), "leg0_R": (0, -24, -10)})
    model.clip("attack", [(0, base), (8, mixed(base, drawn), LINEAR), (HIT, mixed(base, hit)), (16, mixed(base, hit)), (28, base)])
    model.clip("cast", [(0, base), (8, mixed(base, front, {"body": (-22, 0, 0, 0, 0.08, -0.1)}), LINEAR), (HIT, mixed(base, {"body": (8, 0, 0, 0, 0, 0.1), "jaw": (24, 0, 0), "rear": (-30, 0, 0)})), (18, mixed(base, {"body": (6, 0, 0, 0, 0, 0.08), "jaw": (20, 0, 0), "rear": (-20, 0, 0)})), (28, base)])
    model.clip("roar", [(0, base)] + [(8 + i * 4, mixed(base, front, grab_wide, {"body": (-28, 6 if i % 2 else -6, 0, 0, 0.12, 0), "jaw": (20 if i % 2 else -10, 0, 0)})) for i in range(6)] + [(38, base)])
    model.clip("slam", [(0, base), (14, mixed(base, front, grab_wide, {"body": (-34, 0, 0, 0, 0.26, -0.05)}), LINEAR), (20, mixed(base, {"body": (6, 0, 0, 0, -0.1, 0.1)})), (28, mixed(base, {"body": (2, 0, 0, 0, -0.04, 0)})), (40, base)])
    model.clip("hit", [(0, base), (2, mixed(base, {"body": (-10, 8, 8, 0, -0.06, -0.1)})), (6, mixed(base, {"body": (4, 0, -4, 0, -0.03, -0.05)})), (12, base)])
    curled = {}
    for i in range(model.feet):
        curled["leg%d_L" % i] = (0, 0, 74)
        curled["leg%d_R" % i] = (0, 0, -74)
    over = mixed(base, curled, {"body": (0, 0, 178, 0, 0.2 - high, 0)}, {bone: (26, 0, 0) for bone in tails})
    model.clip("death", [(0, base), (3, mixed(base, {"body": (-16, 0, 20, 0, 0.14, 0)}), LINEAR), (10, over), (13, mixed(over, {"body": (0, 0, 170, 0, 0.26 - high, 0)})), (17, over), (20, mixed(over, {"leg0_L": (0, 0, 60), "leg1_R": (0, 0, -60)})), (24, over), (32, over)])


# ---------------------------------------------------------------- soft bodies


def blob(model, high=0.35):
    model.size = 1.0
    model.high = high
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, 0)).bone("top", "body", (0, 0, high)).bone("jaw", "body", (0, -0.3, high * 0.7))
    return model


def blob_moves(model):
    def squash(tall, x=0.0, y=0.0, z=0.0, pitch=0.0, top=0.0):
        wide = 1.0 / math.sqrt(max(tall, 0.2))
        return {"body": (pitch, 0, 0, x, y, z, (wide, tall, wide)), "top": (top, 0, 0), "jaw": (0, 0, 0)}
    base = squash(1.0)
    model.stand = base
    loop(model, "idle", 44, lambda t: squash(1.0 + 0.06 * wave(t), top=3 * wave(t, -0.15)))

    def hop(t, far):
        if t < 0.2:
            return squash(1.0 - 0.3 * math.sin(math.pi * t / 0.2), top=8)
        air = (t - 0.2) / 0.62
        if air < 1.0:
            return squash(1.0 + 0.24 * math.sin(math.pi * air), y=far * math.sin(math.pi * air), pitch=8 * math.cos(math.pi * air), top=-14 * math.cos(math.pi * air))
        return squash(1.0 - 0.24 * math.sin(math.pi * (t - 0.82) / 0.18))
    loop(model, "walk", 22, lambda t: hop(t, 0.2), 14)
    loop(model, "run", 15, lambda t: hop(t, 0.34), 14)
    model.clip("attack", [(0, base), (8, squash(0.62, z=-0.1, top=-16), LINEAR), (HIT, squash(1.25, y=0.22, z=0.42, pitch=24, top=26)), (15, squash(0.7, z=0.34)), (20, squash(1.1, z=0.16)), (28, base)])
    model.clip("cast", [(0, base), (8, squash(0.6, top=-14), LINEAR), (HIT, mixed(squash(1.3, top=10), {"jaw": (20, 0, 0)})), (18, squash(0.9)), (28, base)])
    model.clip("roar", [(0, base)] + [(6 + i * 5, squash(1.3 if i % 2 == 0 else 0.8)) for i in range(5)] + [(38, base)])
    model.clip("slam", [(0, base), (6, squash(0.6)), (14, squash(1.3, y=0.9), LINEAR), (20, squash(0.45)), (26, squash(1.15)), (32, squash(0.95)), (40, base)])
    model.clip("hit", [(0, base), (2, squash(0.72, z=-0.1, pitch=-14)), (6, squash(1.14, z=-0.04)), (12, base)])
    model.clip("death", [(0, base), (4, squash(1.35, y=0.06), LINEAR), (9, squash(0.3)), (13, squash(0.42)), (18, squash(0.16)), (32, squash(0.12))])


# ---------------------------------------------------------------- floating


def floating(model, high=0.9, shoulder=(0.24, 0.1), trail=3, drop=0.2, back=0.06):
    """Ghosts and spirits: no legs, only a tail of cloth or water."""
    model.size = 1.0
    model.high = high
    model.trail = trail
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, high)).bone("head", "body", (0, 0, high + shoulder[1] + 0.1)).bone("jaw", "head", (0, -0.1, high + shoulder[1] + 0.2))
    parent = "body"
    for i in range(trail):
        model.bone("trail%d" % i, parent, (0, back * (i + 1), high - 0.06 - drop * i))
        parent = "trail%d" % i
    for side, x in (("L", 1), ("R", -1)):
        model.bone("arm_" + side, "body", (shoulder[0] * x, 0, high + shoulder[1]))
        model.bone("fore_" + side, "arm_" + side, (shoulder[0] * 1.1 * x, 0, high + shoulder[1] - 0.2))
        model.bone("hand_" + side, "fore_" + side, (shoulder[0] * 1.12 * x, 0, high + shoulder[1] - 0.38))
    return model


def floating_moves(model, arms=(-34, -44)):
    upper, lower = arms
    high = model.high

    def trail(t, far, lean=0.0):
        return {"trail%d" % i: (lean + far * wave(t, -0.14 * i), far * 0.6 * wave(t, 0.25 - 0.14 * i), 0) for i in range(model.trail)}

    def float_at(t, far, tilt):
        return mixed({"body": (tilt, 3 * wave(t, 0.2), 2 * wave(t), 0, 0.05 * wave(t), 0), "head": (-tilt * 0.8 + 2 * wave(t, 0.1), 5 * wave(t), 0), "jaw": (4 + 3 * wave(t), 0, 0), "hand_L": (10, 0, 0), "hand_R": (0, 0, 0),
                      "arm_L": (upper + 6 * wave(t, 0.1), 0, 12 + 4 * wave(t)), "arm_R": (upper + 6 * wave(t, 0.3), 0, -12 - 4 * wave(t, 0.2)), "fore_L": (lower + 6 * wave(t, 0.2), 0, 0), "fore_R": (lower + 6 * wave(t, 0.4), 0, 0)}, trail(t, far, tilt * 0.5))
    base = float_at(0.0, 7, 0)
    model.stand = base
    loop(model, "idle", 64, lambda t: float_at(t, 7, 0), 12)
    loop(model, "walk", 36, lambda t: float_at(t, 9, 12), 12)
    loop(model, "run", 22, lambda t: float_at(t, 12, 26), 12)
    model.clip("attack", [(0, base), (8, mixed(base, {"body": (-16, -24, 0, 0, 0.08, -0.14), "arm_R": (-150, -20, -18), "fore_R": (-54, 0, 0), "arm_L": (-130, 20, 24), "fore_L": (-50, 0, 0), "jaw": (20, 0, 0)}), LINEAR), (HIT, mixed(base, {"body": (26, 18, 0, 0, -0.08, 0.34), "arm_R": (-62, 20, 0), "fore_R": (-6, 0, 0), "hand_R": (60, 0, 0), "arm_L": (-60, -14, 0), "fore_L": (-6, 0, 0), "jaw": (32, 0, 0)}, trail(0.3, 7, 24))),
                          (17, mixed(base, {"body": (20, 20, 0, 0, -0.06, 0.28), "arm_R": (-40, 30, 0), "fore_R": (-14, 0, 0), "arm_L": (-40, -20, 0)})), (28, base)])
    model.clip("cast", [(0, base), (8, mixed(base, {"body": (-14, 0, 0, 0, 0.1, -0.08), "arm_R": (-60, 10, -40), "fore_R": (-96, 0, 0), "arm_L": (-60, -10, 40), "fore_L": (-96, 0, 0)}), LINEAR), (HIT, mixed(base, {"body": (14, 0, 0, 0, 0.0, 0.12), "arm_R": (-90, 6, 0), "fore_R": (-4, 0, 0), "arm_L": (-90, -6, 0), "fore_L": (-4, 0, 0), "jaw": (30, 0, 0)})), (18, mixed(base, {"body": (12, 0, 0, 0, 0.0, 0.1), "arm_R": (-86, 8, 0), "fore_R": (-8, 0, 0), "arm_L": (-86, -8, 0), "fore_L": (-8, 0, 0)})), (28, base)])
    wide = {"body": (-20, 0, 0, 0, 0.16, 0), "head": (-20, 0, 0), "jaw": (34, 0, 0), "arm_R": (-60, 0, -74), "fore_R": (-40, 0, 0), "arm_L": (-60, 0, 74), "fore_L": (-40, 0, 0)}
    model.clip("roar", [(0, base), (7, mixed(base, {"body": (22, 0, 0, 0, -0.1, 0), "arm_R": (-50, 30, 0), "arm_L": (-50, -30, 0)})), (12, mixed(base, wide)), (18, mixed(base, wide, {"head": (-22, 8, 0)})), (26, mixed(base, wide, {"head": (-22, -8, 0)})), (38, base)])
    model.clip("slam", [(0, base), (14, mixed(base, wide, {"body": (-16, 0, 0, 0, 0.5, 0), "arm_R": (-190, 0, -10), "arm_L": (-190, 0, 10)}), LINEAR), (20, mixed(base, {"body": (30, 0, 0, 0, -0.3, 0.1), "arm_R": (-60, 10, 0), "fore_R": (-4, 0, 0), "arm_L": (-60, -10, 0), "fore_L": (-4, 0, 0)})), (28, mixed(base, {"body": (12, 0, 0, 0, -0.14, 0)})), (40, base)])
    model.clip("hit", [(0, base), (2, mixed(base, {"body": (-24, 12, 8, 0, 0.02, -0.16), "jaw": (26, 0, 0), "arm_R": (-70, 0, -40), "arm_L": (-70, 0, 40)})), (6, mixed(base, {"body": (8, 0, 0, 0, 0, -0.06)})), (12, base)])
    low = {"body": (52, 30, 0, 0, 0.12 - high, 0.1), "head": (30, 0, 0), "jaw": (20, 0, 0), "arm_R": (-20, 0, -30), "fore_R": (-8, 0, 0), "arm_L": (-20, 0, 34), "fore_L": (-8, 0, 0)}
    model.clip("death", [(0, base), (4, mixed(base, {"body": (-30, 0, 0, 0, 0.14, -0.06), "head": (-30, 0, 0), "jaw": (34, 0, 0), "arm_R": (-100, 0, -50), "arm_L": (-100, 0, 50)})), (16, mixed(base, low, trail(0.0, 0, 30))), (32, mixed(base, low, trail(0.0, 0, 30)))])


# ---------------------------------------------------------------- without legs


def chain(model, links, high, heads=-0.5, length=1.2):
    """Eels and worms: links in a row, from the head to the tail."""
    model.size = 1.0
    model.high = high
    model.links = links
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, high)).bone("front", "body", (0, heads * 0.45, high)).bone("head", "front", (0, heads * 0.8, high)).bone("jaw", "head", (0, heads * 0.85, high - 0.03))
    parent = "body"
    for i in range(links):
        model.bone("link%d" % i, parent, (0, 0.06 + length * 0.55 * i / links, high))
        parent = "link%d" % i
    return model


def chain_moves(model, rears=22):
    """It holds its front up and winds the rest."""
    high = model.high

    def wind(t, far, raised):
        pose = {"link%d" % i: (0, far * wave(t, -0.16 * i), 0) for i in range(model.links)}
        return mixed(pose, {"body": (0, far * 0.5 * wave(t, 0.1), 0, 0, 0.01 * wave(t * 2), 0), "front": (-raised, -far * 0.6 * wave(t, 0.2), 0), "head": (raised * 0.9, -far * 0.4 * wave(t, 0.3), 0), "jaw": (5, 0, 0)})
    base = wind(0.0, 10, rears)
    model.stand = base
    loop(model, "idle", 60, lambda t: wind(t, 10, rears + 3 * wave(t)), 12)
    loop(model, "walk", 30, lambda t: wind(t, 24, rears * 0.7), 12)
    loop(model, "run", 18, lambda t: wind(t, 30, rears * 0.4), 12)
    model.clip("attack", [(0, base), (8, mixed(base, {"body": (-6, 0, 0, 0, 0.02, -0.16), "front": (-rears * 2.0, 0, 0), "head": (rears * 1.6, 0, 0), "jaw": (16, 0, 0)}), LINEAR), (HIT, mixed(base, {"body": (4, 0, 0, 0, 0.02, 0.4), "front": (4, 0, 0), "head": (-8, 0, 0), "jaw": (46, 0, 0)})), (15, mixed(base, {"body": (4, 0, 0, 0, 0.0, 0.34), "front": (8, 0, 0), "head": (0, 8, 0), "jaw": (0, 0, 0)})), (28, base)])
    model.clip("cast", [(0, base), (8, mixed(base, {"front": (-rears * 2.2, 0, 0), "head": (rears * 1.5, 0, 0)}), LINEAR), (HIT, mixed(base, {"front": (-rears * 0.6, 0, 0), "head": (rears * 0.4, 0, 0), "jaw": (44, 0, 0), "body": (0, 0, 0, 0, 0, 0.12)})), (18, mixed(base, {"front": (-rears * 0.7, 0, 0), "jaw": (40, 0, 0)})), (28, base)])
    model.clip("roar", [(0, base)] + [(9 + i * 5, mixed(base, {"front": (-rears * 2.3, 10 if i % 2 else -10, 0), "head": (rears * 1.1, 0, 0), "jaw": (42, 0, 0)})) for i in range(5)] + [(40, base)])
    model.clip("slam", [(0, base), (14, mixed(base, {"front": (-rears * 2.8, 0, 0), "head": (rears * 1.4, 0, 0), "body": (-20, 0, 0, 0, 0.2, 0)}), LINEAR), (20, mixed(base, {"front": (10, 0, 0), "head": (-6, 0, 0), "body": (4, 0, 0, 0, -0.03, 0.15)})), (40, base)])
    model.clip("hit", [(0, base), (2, mixed(base, {"front": (-rears * 1.8, 20, 0), "head": (-10, 14, 0), "jaw": (30, 0, 0), "body": (0, 0, 8, 0, 0, -0.1)})), (12, base)])
    flat = mixed(base, {"body": (0, 0, 170, 0, 0.0, 0), "front": (0, 24, 0), "head": (0, 20, 0), "jaw": (26, 0, 0)}, {"link%d" % i: (0, 26 if i % 2 else 10, 0) for i in range(model.links)})
    model.clip("death", [(0, base), (4, mixed(base, {"front": (-rears * 2.4, 0, 0), "head": (-20, 0, 0), "jaw": (44, 0, 0)}), LINEAR), (13, flat), (16, mixed(flat, {"body": (0, 0, 176, 0, 0.05, 0)})), (20, flat), (32, flat)])


# ---------------------------------------------------------------- rooted


def rooted(model, stem=(0.12, 0.4), head=(-0.06, 0.78), vine=(0.16, 0.36), reach=0.36):
    model.size = 1.0
    model.bone("root", None, (0, 0, 0)).bone("body", "root", (0, 0, 0)).bone("stem", "body", (0, 0, stem[0])).bone("stem2", "stem", (0, 0, stem[1])).bone("head", "stem2", (0, head[0], head[1])).bone("jaw", "head", (0, head[0], head[1]))
    for side, x in (("L", 1), ("R", -1)):
        model.bone("arm_" + side, "stem", (vine[0] * x, 0, vine[1]))
        model.bone("fore_" + side, "arm_" + side, ((vine[0] + reach) * x, 0, vine[1]))
    return model


def rooted_moves(model):
    def sway(t, far, lean=0.0, hop=0.0):
        return {"body": (0, 4 * far / 5.0 * wave(t), 0, 0, hop * max(wave(t * 2), 0), 0), "stem": (lean * 0.4 + far * 0.5 * wave(t, 0.2), 0, far * wave(t)), "stem2": (lean * 0.3 - far * 0.5 * wave(t, 0.1), 0, far * 0.8 * wave(t, -0.12)), "head": (-lean * 0.5, far * wave(t, -0.2), -far * wave(t, -0.2)), "jaw": (6 + 5 * wave(t * 2), 0, 0),
                "arm_L": (0, 10 * wave(t), 10 + far * 2 * wave(t, 0.3)), "arm_R": (0, 10 * wave(t), -10 - far * 2 * wave(t, 0.5)), "fore_L": (0, -20, far * 3 * wave(t, 0.15)), "fore_R": (0, 20, -far * 3 * wave(t, 0.35))}
    base = sway(0.0, 5)
    model.stand = base
    loop(model, "idle", 64, lambda t: sway(t, 5), 12)
    loop(model, "walk", 26, lambda t: sway(t, 9, 14, 0.05), 12)
    loop(model, "run", 16, lambda t: sway(t, 12, 26, 0.09), 12)
    model.clip("attack", [(0, base), (8, mixed(base, {"stem": (-22, 0, 0), "stem2": (-18, 0, 0), "head": (16, 0, 0), "jaw": (40, 0, 0), "arm_L": (0, 30, 50), "arm_R": (0, -30, -50)}), LINEAR), (HIT, mixed(base, {"stem": (34, 0, 0), "stem2": (40, 0, 0), "head": (-30, 0, 0), "jaw": (54, 0, 0), "arm_L": (0, -74, 0), "arm_R": (0, 74, 0), "fore_L": (0, -30, 0), "fore_R": (0, 30, 0)})),
                          (14, mixed(base, {"stem": (36, 0, 0), "stem2": (42, 0, 0), "head": (-26, 0, 0), "jaw": (0, 0, 0), "arm_L": (0, -80, 0), "arm_R": (0, 80, 0)})), (28, base)])
    model.clip("cast", [(0, base), (8, mixed(base, {"stem": (-18, 0, 0), "stem2": (-26, 0, 0), "head": (6, 0, 0), "arm_L": (0, 0, 46), "arm_R": (0, 0, -46)}), LINEAR), (HIT, mixed(base, {"stem": (14, 0, 0), "stem2": (16, 0, 0), "head": (-14, 0, 0), "jaw": (56, 0, 0), "arm_L": (0, -50, 10), "arm_R": (0, 50, -10)})), (18, mixed(base, {"stem": (12, 0, 0), "stem2": (14, 0, 0), "jaw": (50, 0, 0)})), (28, base)])
    model.clip("roar", [(0, base)] + [(8 + i * 5, mixed(base, {"stem": (-12, 0, 8 if i % 2 else -8), "stem2": (-20, 0, 0), "head": (-14, 0, 0), "jaw": (50, 0, 0), "arm_L": (0, 0, 60), "arm_R": (0, 0, -60), "fore_L": (0, 0, 40 if i % 2 else 10), "fore_R": (0, 0, -40 if i % 2 else -10)})) for i in range(5)] + [(38, base)])
    model.clip("slam", [(0, base), (14, mixed(base, {"stem": (-20, 0, 0), "stem2": (-20, 0, 0), "arm_L": (0, 0, 86), "arm_R": (0, 0, -86), "fore_L": (0, 0, 30), "fore_R": (0, 0, -30)}), LINEAR), (20, mixed(base, {"stem": (20, 0, 0), "stem2": (20, 0, 0), "arm_L": (0, -40, -34), "arm_R": (0, 40, 34), "fore_L": (0, 0, -10), "fore_R": (0, 0, 10)})), (40, base)])
    model.clip("hit", [(0, base), (2, mixed(base, {"stem": (-18, 10, 0), "stem2": (-16, 0, 8), "head": (-12, 0, 0), "jaw": (34, 0, 0)})), (6, mixed(base, {"stem": (8, 0, 0)})), (12, base)])
    down = mixed(base, {"stem": (40, 20, 0), "stem2": (52, 0, 0), "head": (20, 0, 0), "jaw": (20, 0, 0), "arm_L": (0, 0, -22), "arm_R": (0, 0, 22), "fore_L": (0, 0, -6), "fore_R": (0, 0, 6)})
    model.clip("death", [(0, base), (4, mixed(base, {"stem": (-20, 0, 0), "stem2": (-24, 0, 0), "jaw": (50, 0, 0), "arm_L": (0, 0, 50), "arm_R": (0, 0, -50)})), (14, down), (17, mixed(down, {"stem2": (44, 0, 0)})), (21, down), (32, down)])
