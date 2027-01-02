# Pictures

Only the windows use these. Everything in the world is a 3D model, see `models/README.md`, and the
pictures of items, creatures and people are taken of those models by `ui/pictures/`.

Every picture here is an SVG file. They open in any vector editor.

| Folder | What | Used by |
|---|---|---|
| `abilities/` | The drawing on an ability | `Glyph` of an ability |
| `ui/` | Frame ornaments and menu icons | `ui/style/ui_art.gd` |

## Colors

Some colors are stand-ins: `#b4b4b4` becomes the color of the ability, `#dcdcdc` its light side and
`#787878` its dark side. Ornaments have their own stand-ins, listed at the top of `ui/style/ui_art.gd`.
All other colors stay as they are. The outline is `#1c1822`.

## Add a picture for an ability

1. Save an SVG of 64 x 64 in `abilities/`, with the stand-in colors
2. Copy an `.import` file from a neighbor and name it after the new file. It tells Godot to keep the SVG as it is
3. Set the name of the file, without `.svg`, as the `Glyph` of the ability
