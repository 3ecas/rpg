# RPG

Top-down pixel art RPG in Godot 4.7, using placeholder shapes for now.

| Folder | What goes there |
| --- | --- |
| `main/` | The main scene, which connects everything |
| `player/` | Player scene, movement and combat, and the character's bag, gear and bar |
| `enemies/` | Enemy scene, stats and behaviour |
| `items/` | `weapons/`, `armor/` and `consumables/`, one file per item |
| `abilities/` | One folder per ability |
| `world/dungeon/` | The level map, chest contents, tiles and the code that builds them |
| `world/objects/` | Chests, pickups, rubble, gate and exit |
| `ui/` | `hud/`, `action_bar/`, `character_panel/`, `slot/` and `screens/` |
| `shared/` | Small pieces used by several folders |

Common changes:

- Level layout: `world/dungeon/dungeon_map.gd`
- Chest contents: `world/dungeon/chest_loot.gd`
- Action bar slots: `ui/action_bar/action_bar_layout.gd`
- Keys: Project Settings > Input Map
