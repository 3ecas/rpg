# Adding and tweaking

Everything you add or tweak lives in this folder, one file per thing. Click a file in Godot and change it in the Inspector, then press Play. New files are found on their own, no code needed.

**To add something:** right click a similar file, choose Duplicate, and change its `Id` and the rest. Ids are lowercase with underscores and must be unique within their kind.

**If something is wrong**, such as a misspelled name, the game still starts and the Debugger panel shows a warning that names the file.

## Tweaking

| To change | Open |
| --- | --- |
| Health, damage, experience, coins and loot chances of the whole game | `balance.tres` |
| How good and how common each rarity is | `rarities/` |
| All fighters, casters, swarms or bosses at once | `enemies/roles/` |
| One creature | its file, under "Compared to its role" |
| All plate, leather or cloth at once | `items/armor/weights/` |
| One weapon, potion, food or ring, in every region | its file in `items/` |
| Gathering time, tools, yields and how long things take to return | `harvest/` |
| A region's level, colors, trees, rocks or towns | `regions/<name>/region.tres` |
| Names and jobs of people | `people.tres` |

## Adding

| To add | Make a file in | Good to know |
| --- | --- | --- |
| Weapon, armor, ring, potion, food | the folders of `items/` | One file gives you the item in every region. "Where to get it" holds the shops, the workplace and the ingredients |
| One single item | `items/` | Use an `ItemData`, as in `items/starting/`. Put it in a shop with "Starter Stock" of a station, or in a chest in `world/dungeon/chest_loot.gd` |
| Material | `items/materials/` | Point `Material` at one that regions have, or add a new name and color to every region |
| Mob or animal | `regions/<name>/mobs/` or `animals/` | Pick a role. It gets its own hunting quest |
| Spell | `abilities/` | Pick an effect and the level it is learned at |
| Quest | `quests/tasks/` | Leave `Regions` empty for everywhere. `{target}` becomes the name of what is asked for |
| Shop or workplace | `stations/` | Then name its id in the items it sells or makes |
| Something to gather | `harvest/` | It gives an item type, so add that first |
| Region | `regions/` | Duplicate a whole region folder. Give it its own id (the same as the folder), levels, center, creature ids and town names. Its center has to touch its neighbors, so roads can reach it |

## Names used in the files

- Materials: wood, stone, metal, gem, herb, fruit, meat, hide, cloth, essence
- Stations: general, weapons, armor, smith, workbench, jeweler, alchemist, cook
- Roles: fighter, fast, tank, caster, swarm, calm, shy, boss
- Boss attacks: slam, nova, volley, charge, summon
- Placeholder patterns for items: the names in `shared/placeholder_art.gd`. Set `Icon` to use real art instead

## Still in code

New kinds of behavior, such as a new spell effect (`player/casting.gd`), a new boss attack (`enemies/boss_attacks.gd`) or a new way to fight (`enemies/enemy.gd`). The starting cave is drawn in `world/dungeon/dungeon_map.gd`.
