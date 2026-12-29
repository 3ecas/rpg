# RPG

Top-down pixel art RPG in Godot 4.7, using placeholder shapes for now.

| Folder | What goes there |
| --- | --- |
| `player/` | Player scene, movement and combat, experience, and the character's bag, gear and bar |
| `enemies/` | Enemy scene and behaviour, with one file per enemy in `types/` |
| `items/` | `weapons/`, `armor/` and `consumables/`, one file per item |
| `abilities/` | One folder per ability |
| `world/` | `world.tscn`, the main scene and the only level scene |
| `world/dungeon/` | The dungeon map, chest contents, tiles and the code that builds them |
| `world/forest/` | The forest, its trees and its settings |
| `world/objects/` | Chests, pickups, rubble and the gate |
| `ui/` | `hud/`, `action_bar/`, `character_panel/`, `slot/` and `screens/` |
| `shared/` | Small pieces used by several folders |

Common changes:

- Dungeon layout: `world/dungeon/dungeon_map.gd`
- Chest contents: `world/dungeon/chest_loot.gd`
- Forest size, trees and enemies: `world/forest/forest_settings.gd`
- Level costs and rewards: `player/experience.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
