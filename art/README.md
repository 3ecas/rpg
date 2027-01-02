# Pictures

Every picture in the game is an SVG file here. They open in any vector editor.

| Folder | What | Used by |
|---|---|---|
| `items/` | Everything in the bag | `Shape` of an item or item type |
| `abilities/` | The drawing on an ability | `Glyph` of an ability |
| `creatures/` | Mobs, animals, bosses, soldiers | `Look` of a mob |
| `nature/` | Trees, rocks, ore, plants, grass | `Tree` of a region, `Look` in `data/harvest/` |
| `places/` | Shops, chests, gates, pillars | The kind of station |
| `people/` | Body, hair and helmet of people and the hero | `shared/person_art.gd` |
| `ui/` | Frame ornaments and menu icons | `ui/style/ui_art.gd` |

## Colors

One drawing serves every region, because some colors are stand-ins:

- `#b4b4b4` becomes the color of the thing, `#dcdcdc` its light side, `#787878` its dark side
- `#80542e` becomes the color of the wood on trees
- People and ornaments have their own stand-ins, listed at the top of the two scripts above

All other colors stay as they are. The outline is `#1c1822`.

## Add a picture

1. Save an SVG of 64 x 64 in the right folder, with the stand-in colors
2. Copy an `.import` file from a neighbor and name it after the new file. It tells Godot to keep the SVG as it is
3. Set the name of the file, without `.svg`, in the data file of the thing

The ground has no files. `world/generation/ground.gdshader` draws it from the kind and color of each tile.
