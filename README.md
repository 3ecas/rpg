# RPG

Top-down pixel art RPG in Godot 4.7, using placeholder shapes for now.

| Folder | What goes there |
| --- | --- |
| `player/` | Player scene, movement and combat, gathering, experience, and the character's bag, gear and bar |
| `enemies/` | Enemy scene and behaviour, with one file per enemy in `types/` |
| `items/` | `weapons/`, `armor/`, `consumables/` and `materials/`, one file per item |
| `crafting/` | `cooking/` and `smithing/`, one file per recipe |
| `shops/` | What each shop sells |
| `abilities/` | One folder per ability |
| `world/` | `world.tscn`, the main scene and the only level scene |
| `world/dungeon/` | The dungeon map, chest contents, tiles and the code that builds them |
| `world/forest/` | The forest and its settings |
| `world/village/` | The village map, its stations and its settings |
| `world/harvest/` | Trees and rocks: what they need and give, how long gathering takes and when they return |
| `world/objects/` | Chests, pickups, rubble, the gate, and the stations in the village |
| `ui/` | `hud/`, `action_bar/`, `character_panel/`, `slot/`, `windows/` and `screens/` |
| `shared/` | Small pieces used by several folders |

Common changes:

- Dungeon layout: `world/dungeon/dungeon_map.gd`
- Chest contents: `world/dungeon/chest_loot.gd`
- Forest size, trees and enemies: `world/forest/forest_settings.gd`
- Village layout: `world/village/village_map.gd`
- Developer teleports: `_add_developer_tab` in `world/world.gd`
- Prices: `price` in each item file
- Level costs and rewards: `player/experience.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
