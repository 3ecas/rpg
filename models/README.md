# Models

Every model is made by a script in `source/`, run by Blender 5. The `.glb` files are the result, and
the game only needs those.

| Folder | What | Made in |
|---|---|---|
| `people/` | The hero, townsfolk, hair and armor | `source/people.py` |
| `creatures/` | Animals, monsters and bosses | `source/animals.py`, `source/monsters.py` |
| `nature/` | Trees, stones, ores, plants and ground decoration | `source/nature.py` |
| `places/` | Houses, walls, shops, chests and other things in towns | `source/places.py` |
| `items/` | Weapons, food, potions, materials | `source/things.py` |

`source/kit.py` has the building blocks and `source/rigs.py` the skeletons with their movements.

## Make them again

From `models/source/`:

```
blender --background --factory-startup --python build.py -- wolf human
```

Name the models or sets you want, or none for all. Godot picks up the new files by itself.

## Colors

One file serves many colors. Parts painted with the main or second stand-in color take the colors of
the creature, region or item in the game. All other parts keep their own. `model.gdshader` does this,
and also the white flash of a hit, the rim of light, and the holes in whatever stands before the hero.

## Movements

Creatures of the same build share a skeleton and its movements, such as idle, walk, attack, hurt and
die. A new creature on an existing skeleton moves right away.

## Add a creature

1. Copy the function of a similar one in `source/animals.py` or `source/monsters.py`, and add it to `ALL`
2. Run the command above with its name
3. Set the name of the file as `Look` of a creature in `data/`

## What they were modeled after

Every model is our own. These were studied for proportions, shapes and movement, and nothing was copied:

- Minecraft Dungeons: snappy movement of stiff parts, the camera, light and effects
- KayKit by Kay Lousberg (kaylousberg.itch.io): big heads, chunky rounded shapes, blob trees, timber houses
- Quaternius (quaternius.com): proportions of animals and monsters
