# RPG

Top-down RPG in Godot 4.7, using placeholder shapes for now. One big world, no loading screens.

Keys: WASD move, LMB RMB Q E fight, 1 to 4 food and potions, F use or talk, Tab character, M map, P quests.

| Folder | What goes there |
| --- | --- |
| `progression/` | The one scale for health, damage, armor, prices and experience, and the rarities |
| `player/` | Movement, fighting, casting, gathering, experience, and the bag, gear and bar |
| `abilities/` | Every ability, and the bolts and blasts they make |
| `enemies/` | Behaviour, ways to fight, boss attacks and loot. `types/` has the mobs of the starting cave |
| `items/` | Starting items as files, and `item_catalog.gd`, which builds all tiers of everything else |
| `crafting/` | Every recipe, by station |
| `shops/` | What each kind of shop sells |
| `quests/` | The quests of every region, and the log of the player |
| `npcs/` | The people of the settlements |
| `world/` | `world.tscn`, the main scene and the only level scene |
| `world/regions/` | One file per region: place, colors, towns, materials, mobs, animals, boss and story |
| `world/generation/` | The functions that shape coasts, rivers, woods, roads and what stands where |
| `world/streaming/` | Loads the world around the player, and remembers what is gathered or defeated |
| `world/settlements/` | Streets, houses, walls and shops |
| `world/dungeon/` | The starting cave |
| `world/harvest/` | What can be gathered and how |
| `world/objects/` | Chests, pickups, rubble, stations and standing stones |
| `ui/` | `hud/`, `map/`, `quests/`, `action_bar/`, `character_panel/`, `slot/`, `windows/` and `screens/` |
| `shared/` | Small pieces used by several folders |

Common changes:

- Balance of the whole game: `progression/scaling.gd`
- A region's look, mobs, materials or towns: its file in `world/regions/`
- A new region: add a file there and list it in `regions.gd`
- A different world: `SEED` in `world/generation/world_map.gd`
- A new weapon, armor or talisman type: `items/weapons/`, `items/armor/`, `items/talismans/`
- A new spell: one line in `abilities/spells.gd`
- Recipes: `crafting/recipe_book.gd`
- Developer tab: `world/developer_tools.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
