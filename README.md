# RPG

Top-down RPG in Godot 4.7, in 3D, with models made in Blender. One big world, no loading screens.

Keys: right click to walk, fight, gather, talk and shop, left click to select and see stats, Q W E R and A S D F abilities, 1 to 4 food, potions and snares, G call your companions, Space use or talk, mouse wheel camera distance, Tab character, M map, P journal, O encyclopedia, Esc menu, settings and saving.

**To add or tweak something, go to [`data/`](data/README.md).** That folder holds all content, one file per thing. The other folders hold the code that brings it to life.

| Folder | What goes there |
| --- | --- |
| `data/` | Balance, the shape of the world, the two factions, regions, creatures, items, abilities, quests, shops and gathering |
| `progression/` | How everything grows with level, and the rarities |
| `player/` | Movement, fighting, casting, gathering, experience, and the bag, gear and bar |
| `abilities/` | What an ability is, and the bolts, blasts, charges, vortexes and fields they make |
| `models/` | Every 3D model, and the [Blender scripts](models/README.md) that make them |
| `figures/` | People and creatures in the world: their colors, gear and movements |
| `effects/` | Everything that glows, flies or explodes |
| `stage/` | The 3D scene: camera, light, fog and colors. The rules of the game stay on a flat plane below it |
| `art/` | The pictures on abilities, stats and window frames |
| `stats/` | The stats that items, abilities and creatures show, each with an icon. Their power from 1 to 100 is in `items/item_power.gd` |
| `enemies/` | Behavior, boss attacks and loot |
| `companions/` | Caught creatures: who you have, their levels, and how they walk and fight with you |
| `items/` | What an item is. `types/` has one script per sort of item |
| `crafting/`, `shops/` | Turn the items' "Where to get it" into recipes and stock |
| `quests/` | The main story, the other quests of every region, the log of the player, and where a quest goes on |
| `codex/` | Collects everything for the encyclopedia |
| `saving/` | Save files, and what goes into them |
| `npcs/` | The people of the settlements |
| `world/` | `world.tscn`, the main scene and the only level scene |
| `world/generation/` | The functions that shape coasts, rivers, woods, roads and what stands where |
| `world/spawning/` | Camps: which creature lives where. How many, how big and how far apart is at the top of `camps.gd` |
| `navigation/` | Path finding and wandering, for the player, creatures, soldiers and companions |
| `world/war/` | The two sides, who holds which outpost, attacks and garrisons |
| `world/streaming/` | Loads the world around the player, and remembers what is gathered or defeated |
| `world/regions/`, `world/settlements/`, `world/harvest/`, `world/objects/`, `world/dungeon/` | The parts of the world |
| `ui/` | `style/` (skins, generated textures and the theme of every window), `hud/`, `map/`, `war/`, `companions/`, `quests/` (the journal), `codex/`, `item_card/`, `stats/` (icons with numbers), `action_bar/`, `character_panel/`, `slot/`, `windows/` and `screens/` |
| `shared/` | Small pieces used by several folders, such as the loader and the checker for `data/` |

The story: 12 chapters, one for each region on the mainland, from waking up at level 1 to the crater at level 60. Steps ask for armor, weapons, tools and food before the hard fights. An arrow shows where to go. Islands have bosses and tasks of their own.

The war: on leaving the cave you join Light or Darkness. Outposts change hands by fighting, with you or without you. Settlements are safe for both sides, and ferries reach the islands.

Changes outside `data/`:

- How the player moves: the numbers at the top of `player/player.gd`
- Developer tab: `world/developer_tools.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
