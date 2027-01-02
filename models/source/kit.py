"""The tools every model is made with: shapes, colors, bones, clips and the export.

Work in meters. X is to the side (a creature's left is +X), -Y is the front and
Z is up. Every bone stands upright, so turning one always means the same:
(pitch, yaw, roll) in degrees. Pitch leans forward and swings hanging legs back,
yaw turns to the left, roll lifts the left side.
"""
import math
import os

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

FPS = 30
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))

# What the game colors. 0 keeps the color of the model. See model.gdshader.
KEEP, MAIN, SECOND, SKIN, HAIR, LEGS, BOOTS, HANDS = range(8)


def rgb(text):
    """A web color as light, the way a model stores it."""
    text = text.lstrip("#")
    parts = [int(text[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts)


def gray(value):
    """For parts the game colors: 1 is the color itself."""
    return (value, value, value)


# ---------------------------------------------------------------- shapes


class Shape:
    """Corners and faces that can be moved around before they join a model."""

    def __init__(self, verts, faces):
        self.verts = [Vector(v) for v in verts]
        self.faces = [tuple(f) for f in faces]

    def _all(self, matrix):
        self.verts = [matrix @ v for v in self.verts]
        if matrix.determinant() < 0:
            self.faces = [tuple(reversed(f)) for f in self.faces]
        return self

    def at(self, x=0.0, y=0.0, z=0.0):
        return self._all(Matrix.Translation((x, y, z)))

    def rot(self, x=0.0, y=0.0, z=0.0):
        """Degrees around the axes of the world, x first."""
        return self._all(Euler((math.radians(x), math.radians(y), math.radians(z)), "XYZ").to_matrix().to_4x4())

    def size(self, x=1.0, y=None, z=None):
        y = x if y is None else y
        z = x if z is None else z
        return self._all(Matrix.Diagonal((x, y, z, 1.0)))

    def flip(self):
        """The same on the other side."""
        return self.copy()._all(Matrix.Diagonal((-1.0, 1.0, 1.0, 1.0)))

    def copy(self):
        return Shape(self.verts, self.faces)

    def bend(self, move):
        """Moves every corner with a function."""
        self.verts = [Vector(move(v)) for v in self.verts]
        return self

    def rough(self, amount, seed=1):
        """Uneven, for stone and wood."""
        import random
        dice = random.Random(seed)
        known = {}
        for i, v in enumerate(self.verts):
            key = (round(v.x, 4), round(v.y, 4), round(v.z, 4))
            if key not in known:
                known[key] = Vector((dice.uniform(-1, 1), dice.uniform(-1, 1), dice.uniform(-1, 1))) * amount
            self.verts[i] = v + known[key]
        return self

    def __add__(self, other):
        start = len(self.verts)
        return Shape(self.verts + other.verts, self.faces + [tuple(i + start for i in f) for f in other.faces])


def _from_bmesh(bm):
    bm.verts.index_update()
    shape = Shape([v.co for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces])
    bm.free()
    return shape


def box(x, y, z, bevel=0.03, top=1.0, top_y=None, steps=1):
    """A block with soft edges. `top` makes the upper end wider or narrower."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    top_y = top if top_y is None else top_y
    for v in bm.verts:
        high = v.co.z > 0
        v.co = Vector((v.co.x * x * (top if high else 1.0), v.co.y * y * (top_y if high else 1.0), v.co.z * z))
    if bevel > 0.0:
        bevel = min(bevel, x * 0.49, y * 0.49, z * 0.49, x * top * 0.49 if top > 0.05 else 9, y * top_y * 0.49 if top_y > 0.05 else 9)
        bmesh.ops.bevel(bm, geom=bm.edges[:] + bm.verts[:], offset=bevel, segments=steps, profile=0.5, affect="EDGES", clamp_overlap=True)
    return _from_bmesh(bm)


def ball(x, y=None, z=None, around=10, rows=6):
    y = x if y is None else y
    z = x if z is None else z
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=around, v_segments=rows, radius=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * x, v.co.y * y, v.co.z * z))
    return _from_bmesh(bm)


def rock(x, y=None, z=None, rough=0.12, seed=1, detail=1):
    """A stone with flat sides."""
    y = x if y is None else y
    z = x if z is None else z
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=1.0)
    shape = _from_bmesh(bm).rough(rough, seed)
    return shape.size(x, y, z)


def cone(radius, high, top=0.0, around=8, foot=0.0):
    """Stands on its base at z = 0. `foot` rounds the base by this much."""
    profile = [(radius - foot, 0.0), (radius, foot)] if foot > 0.0 else [(radius, 0.0)]
    return turned(profile + [(top, high)], around)


def turned(profile, around=10):
    """A profile of (radius, height) turned around the middle."""
    verts, rows = [], []
    for radius, high in profile:
        if radius <= 0.0001:
            rows.append([len(verts)])
            verts.append((0.0, 0.0, high))
        else:
            rows.append(list(range(len(verts), len(verts) + around)))
            for i in range(around):
                angle = math.tau * i / around
                verts.append((math.cos(angle) * radius, math.sin(angle) * radius, high))
    faces = []
    for a, b in zip(rows, rows[1:]):
        for i in range(around):
            j = (i + 1) % around
            if len(a) == 1 and len(b) == 1:
                continue
            if len(a) == 1:
                faces.append((a[0], b[j], b[i]))
            elif len(b) == 1:
                faces.append((a[i], a[j], b[0]))
            else:
                faces.append((a[i], a[j], b[j], b[i]))
    if len(rows[0]) > 1:
        faces.append(tuple(reversed(rows[0])))
    if len(rows[-1]) > 1:
        faces.append(tuple(rows[-1]))
    return Shape(verts, faces)


def tube(points, sizes, around=8, flat=1.0, up=(0.0, 0.0, 1.0), ends=True):
    """A body along a line. Each size is a radius or (sideways, upwards).
    The ends are rounded off."""
    points = [Vector(p) for p in points]
    sizes = [(s, s * flat) if not isinstance(s, tuple) else s for s in sizes]
    if ends:
        first = (points[0] - points[1]).normalized() * min(sizes[0]) * 0.5
        last = (points[-1] - points[-2]).normalized() * min(sizes[-1]) * 0.5
        points = [points[0] + first] + points + [points[-1] + last]
        sizes = [(sizes[0][0] * 0.55, sizes[0][1] * 0.55)] + sizes + [(sizes[-1][0] * 0.55, sizes[-1][1] * 0.55)]
    up = Vector(up)
    verts, faces = [], []
    for i, point in enumerate(points):
        way = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
        side = way.cross(up)
        side = Vector((1.0, 0.0, 0.0)) if side.length < 0.01 else side.normalized()
        over = side.cross(way).normalized()
        for k in range(around):
            angle = math.tau * k / around
            verts.append(point + side * math.cos(angle) * sizes[i][0] + over * math.sin(angle) * sizes[i][1])
    for i in range(len(points) - 1):
        for k in range(around):
            j = (k + 1) % around
            a, b = i * around, (i + 1) * around
            faces.append((a + k, b + k, b + j, a + j))
    faces.append(tuple(range(around)))
    faces.append(tuple(reversed(range(len(verts) - around, len(verts)))))
    shape = Shape(verts, faces)
    return _outward(shape)


def plate(outline, thick, edge=0.0, edge_size=0.72):
    """A flat piece cut from an outline of (x, z), `thick` deep along Y.
    With `edge` the rim gets that thin, like the edge of a blade."""
    n = len(outline)
    if edge > 0.0 or edge_size < 0.72:
        middle = Vector((sum(p[0] for p in outline) / n, sum(p[1] for p in outline) / n))
        inner = [middle + (Vector(p) - middle) * edge_size for p in outline]
        rows = [[(p[0], -thick / 2, p[1]) for p in inner], [(p[0], -edge / 2, p[1]) for p in outline], [(p[0], edge / 2, p[1]) for p in outline], [(p[0], thick / 2, p[1]) for p in inner]]
    else:
        rows = [[(p[0], -thick / 2, p[1]) for p in outline], [(p[0], thick / 2, p[1]) for p in outline]]
    verts = [v for row in rows for v in row]
    faces = []
    for r in range(len(rows) - 1):
        for i in range(n):
            j = (i + 1) % n
            faces.append((r * n + i, (r + 1) * n + i, (r + 1) * n + j, r * n + j))
    last = (len(rows) - 1) * n
    faces.append(tuple(range(n)))
    faces.append(tuple(reversed(range(last, last + n))))
    return _outward(Shape(verts, faces))


def blade(length, wide, thick, tip=0.25, root=0.9, curve=0.0, around=None):
    """A sword blade standing up from z = 0: diamond cut, with a point.
    The edge looks to the front."""
    steps = 5
    verts, faces = [], []
    for i in range(steps):
        share = i / (steps - 1) * (1.0 - tip)
        half = wide / 2 * (root + (1.0 - root) * share)
        lean = curve * share * share
        z = share * length
        verts += [(0, -half - lean, z), (thick / 2, -lean, z), (0, half - lean, z), (-thick / 2, -lean, z)]
    top = len(verts)
    verts.append((0, -curve, length))
    for i in range(steps - 1):
        for k in range(4):
            j = (k + 1) % 4
            faces.append((i * 4 + k, i * 4 + j, i * 4 + 4 + j, i * 4 + 4 + k))
    for k in range(4):
        faces.append(((steps - 1) * 4 + k, (steps - 1) * 4 + (k + 1) % 4, top))
    faces.append((3, 2, 1, 0))
    return _outward(Shape(verts, faces))


def ring(radius, thick, around=14, sides=6, arc=360.0, flat=1.0):
    """A hoop lying on the ground, or a part of one."""
    closed = arc >= 360.0
    steps = around if closed else around + 1
    verts, faces = [], []
    for i in range(steps):
        angle = math.radians(arc) * i / around
        for k in range(sides):
            turn = math.tau * k / sides
            away = radius + math.cos(turn) * thick
            verts.append((math.cos(angle) * away, math.sin(angle) * away, math.sin(turn) * thick * flat))
    for i in range(around if closed else steps - 1):
        for k in range(sides):
            a, b, j = i * sides, (i + 1) % steps * sides, (k + 1) % sides
            faces.append((a + k, b + k, b + j, a + j))
    if not closed:
        faces.append(tuple(range(sides)))
        faces.append(tuple(reversed(range(len(verts) - sides, len(verts)))))
    return _outward(Shape(verts, faces))


def _outward(shape):
    bm = bmesh.new()
    verts = [bm.verts.new(v) for v in shape.verts]
    for face in shape.faces:
        try:
            bm.faces.new([verts[i] for i in face])
        except ValueError:
            pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _from_bmesh(bm)


# ---------------------------------------------------------------- models


class Model:
    """Parts with colors that become one or more meshes, with or without bones."""

    def __init__(self, name):
        self.name = name
        self.bones = {}
        self.order = []
        self.pieces = {}
        self.piece = name
        self.clips = []

    def bone(self, name, parent, at):
        """`at` is where it turns."""
        self.bones[name] = (parent, Vector(at))
        self.order.append(name)
        return self

    def joint(self, name):
        return self.bones[name][1]

    def use(self, piece):
        """The next parts go into an own mesh, which the game can hide."""
        self.piece = piece
        return self

    def add(self, shape, color, bone=None, tint=KEEP, glow=0.0, metal=0.0, smooth=50.0, shade=0.22, sway=0.0):
        """`shade` darkens the lower end, like soft light from above."""
        if isinstance(color, str):
            color = rgb(color)
        self.pieces.setdefault(self.piece, []).append((shape.copy(), color, bone, tint, glow, metal, smooth, shade, sway))
        return self

    def both(self, shape, color, bone, **more):
        """On the left, and mirrored on the right. The bone name ends in L."""
        self.add(shape, color, bone, **more)
        other = bone[:-1] + "R" if bone is not None and bone.endswith("L") else bone
        return self.add(shape.flip(), color, other, **more)

    def clip(self, name, keys, loop=False):
        """keys: (frame, {bone: (pitch, yaw, roll[, x, y, z[, size]])}[, easing])."""
        self.clips.append((name, keys, loop))

    # ------------------------------------------------------------ export

    def _mesh(self, piece):
        verts, faces, colors, marks, extras, smooths, groups = [], [], [], [], [], [], []
        for shape, color, bone, tint, glow, metal, smooth, shade, sway in self.pieces[piece]:
            start = len(verts)
            low = min(v.z for v in shape.verts)
            high = max(max(v.z for v in shape.verts) - low, 0.001)
            verts += shape.verts
            groups += [bone] * len(shape.verts)
            for face in shape.faces:
                faces.append([i + start for i in face])
                smooths.append(smooth)
                for i in face:
                    light = 1.0 + shade * ((shape.verts[i].z - low) / high - 0.72)
                    colors.append([min(c * light, 4.0) for c in color])
                    marks.append(((tint + 0.5) / 8.0, 1.0 - glow))
                    extras.append((metal, 1.0 - sway * max(shape.verts[i].z, 0.0)))
        mesh = bpy.data.meshes.new(piece)
        mesh.from_pydata(verts, [], faces)
        mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
        paint = mesh.color_attributes.new("Color", "FLOAT_COLOR", "CORNER")
        uv = mesh.uv_layers.new(name="Marks")
        more = mesh.uv_layers.new(name="More")
        for i in range(len(colors)):
            paint.data[i].color = (*colors[i], 1.0)
            uv.data[i].uv = marks[i]
            more.data[i].uv = extras[i]
        mesh.normals_split_custom_set(_soft_normals(mesh, smooths))
        return mesh, groups

    def build(self):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        scene = bpy.context.scene
        scene.render.fps = FPS
        material = bpy.data.materials.new("model")
        rig = None
        if self.bones:
            data = bpy.data.armatures.new("Rig")
            rig = bpy.data.objects.new("Rig", data)
            scene.collection.objects.link(rig)
            bpy.context.view_layer.objects.active = rig
            bpy.ops.object.mode_set(mode="EDIT")
            for name in self.order:
                parent, at = self.bones[name]
                bone = data.edit_bones.new(name)
                bone.head = at
                bone.tail = at + Vector((0.0, 0.0, 0.1))
                bone.roll = 0.0
                if parent is not None:
                    bone.parent = data.edit_bones[parent]
            bpy.ops.object.mode_set(mode="OBJECT")
        for piece in self.pieces:
            mesh, groups = self._mesh(piece)
            mesh.materials.append(material)
            thing = bpy.data.objects.new(piece, mesh)
            scene.collection.objects.link(thing)
            if rig is not None:
                thing.parent = rig
                members = {}
                for i, bone in enumerate(groups):
                    members.setdefault(bone or self.order[0], []).append(i)
                for bone, found in members.items():
                    if bone not in self.bones:
                        raise KeyError("%s has no bone %s" % (self.name, bone))
                    thing.vertex_groups.new(name=bone).add(found, 1.0, "REPLACE")
                thing.modifiers.new("Rig", "ARMATURE").object = rig
        for name, keys, _ in self.clips:
            self._act(rig, name, keys)
        return rig

    def _act(self, rig, name, keys):
        rig.animation_data_create()
        action = bpy.data.actions.new(name)
        rig.animation_data.action = action
        used = {}
        for key in keys:
            for bone, pose in key[1].items():
                if bone in self.bones:
                    used.setdefault(bone, []).append((key[0], pose, key[2] if len(key) > 2 else None))
        # Every clip sets every bone, so nothing stays behind from the one before.
        for bone in self.order:
            frames = used.get(bone, [(keys[0][0], (0, 0, 0), None)])
            posed = rig.pose.bones[bone]
            posed.rotation_mode = "XYZ"
            for frame, pose, easing in frames:
                posed.rotation_euler = [math.radians(a) for a in pose[:3]]
                # Upright bones: y is up and z is to the front.
                move = pose[3:6] if len(pose) > 3 else (0.0, 0.0, 0.0)
                posed.location = move
                size = pose[6] if len(pose) > 6 else (1.0, 1.0, 1.0)
                posed.scale = size if isinstance(size, tuple) else (size, size, size)
                posed.keyframe_insert("rotation_euler", frame=frame)
                posed.keyframe_insert("location", frame=frame)
                posed.keyframe_insert("scale", frame=frame)
        if any(len(key) > 2 for key in keys):
            easing = {key[0]: key[2] for key in keys if len(key) > 2}
            for curve in _curves(action):
                for point in curve.keyframe_points:
                    if round(point.co.x) in easing:
                        point.interpolation = easing[round(point.co.x)]
        last = max(key[0] for key in keys)
        action.use_frame_range = True
        action.frame_start, action.frame_end = 0, last
        rig.animation_data.action = None

    def export(self, folder):
        self.build()
        path = os.path.join(OUT, folder)
        os.makedirs(path, exist_ok=True)
        target = os.path.join(path, self.name + ".glb")
        bpy.ops.export_scene.gltf(
            filepath=target, export_format="GLB", export_yup=True, export_apply=False,
            export_materials="PLACEHOLDER", export_vertex_color="ACTIVE", export_all_vertex_colors=False,
            export_normals=True, export_tangents=False, export_texcoords=True,
            export_animations=bool(self.clips), export_animation_mode="ACTIONS", export_force_sampling=True,
            export_optimize_animation_size=True, export_skins=True, export_morph=False,
            export_frame_range=False, export_anim_slide_to_zero=True)
        count = sum(len(f) - 2 for piece in self.pieces.values() for part in piece for f in part[0].faces)
        print("MODEL %s/%s %d triangles, %d bones, %d clips, %d KB" % (folder, self.name, count, len(self.bones), len(self.clips), os.path.getsize(target) // 1024))


def _curves(action):
    found = []
    for layer in action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                found += bag.fcurves
    return found


def _soft_normals(mesh, limits):
    """Big sides stay flat and only soft edges are round, like a good toy."""
    sides = [(Vector(p.normal), p.area) for p in mesh.polygons]
    around = {}
    for p in mesh.polygons:
        for v in p.vertices:
            around.setdefault(v, []).append(p.index)
    normals = []
    for p in mesh.polygons:
        mine = sides[p.index][0]
        limit = math.cos(math.radians(limits[p.index]))
        for v in p.vertices:
            total = Vector((0.0, 0.0, 0.0))
            for other in around[v]:
                normal, area = sides[other]
                if normal.dot(mine) >= limit:
                    total += normal * area
            normals.append(total.normalized() if total.length > 0.0 else mine)
    return normals
