# RPG

Top-down RPG in Godot 4.7, using placeholder shapes for now. One big world, no loading screens.

Keys: WASD move, LMB RMB Q E fight, 1 to 4 food, potions and snares, G call your companions, F use or talk, Tab character, M map, P quests.

**To add or tweak something, go to [`data/`](data/README.md).** That folder holds all content, one file per thing. The other folders hold the code that brings it to life.

| Folder | What goes there |
| --- | --- |
| `data/` | Balance, the shape of the world, the two factions, regions, creatures, items, abilities, quests, shops and gathering |
| `progression/` | How everything grows with level, and the rarities |
| `player/` | Movement, fighting, casting, gathering, experience, and the bag, gear and bar |
| `abilities/` | What an ability is, and the bolts and blasts they make |
| `enemies/` | Behavior, boss attacks and loot |
| `companions/` | Caught creatures: who you have, their levels, and how they walk and fight with you |
| `items/` | What an item is. `types/` has one script per sort of item |
| `crafting/`, `shops/` | Turn the items' "Where to get it" into recipes and stock |
| `quests/` | Writes the quests of every region, and the log of the player |
| `npcs/` | The people of the settlements |
| `world/` | `world.tscn`, the main scene and the only level scene |
| `world/generation/` | The functions that shape coasts, rivers, woods, roads and what stands where |
| `world/war/` | The two sides, who holds which outpost, attacks and garrisons |
| `world/streaming/` | Loads the world around the player, and remembers what is gathered or defeated |
| `world/regions/`, `world/settlements/`, `world/harvest/`, `world/objects/`, `world/dungeon/` | The parts of the world |
| `ui/` | `hud/`, `map/`, `war/`, `companions/`, `quests/`, `action_bar/`, `character_panel/`, `slot/`, `windows/` and `screens/` |
| `shared/` | Small pieces used by several folders, such as the loader and the checker for `data/` |

The war: on leaving the cave you join Light or Darkness. Outposts change hands by fighting, with you or without you. Settlements are safe for both sides, and ferries reach the islands.

Changes outside `data/`:

- How the player moves: the numbers at the top of `player/player.gd`
- Developer tab: `world/developer_tools.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
