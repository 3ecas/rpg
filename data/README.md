# Adding and tweaking

Everything you add or tweak lives in this folder, one file per thing. Click a file in Godot and change it in the Inspector, then press Play. New files are found on their own, no code needed.

**To add something:** right click a similar file, choose Duplicate, and change its `Id` and the rest. Ids are lowercase with underscores and must be unique within their kind.

**If something is wrong**, such as a misspelled name, the game still starts and the Debugger panel shows a warning that names the file.

## Tweaking

| To change | Open |
| --- | --- |
| Health, damage, experience, coins and loot chances of the whole game | `balance.tres` |
| How dangerous the game is | `balance.tres`, the groups "Mobs at level 1" and "Danger" |
| How strong companions are, how many you can have, how hard they are to catch | `balance.tres`, the group "Companions" |
| One snare, orb or treat | its file in `items/companions/` |
| How small an island can be, and which ones stay plain | `world.tres`, the group "Sea" |
| How often sides attack, how long it takes to capture, how many patrols there are | `balance.tres`, the group "War" |
| The shape of the continent: bays, coasts, small islands, or a whole new world | `world.tres`. Each bay is x, y and size in tiles |
| The names, colors and soldiers of Light and Darkness | `factions/` |
| Which side a region belongs to | `Faction` in its `region.tres`: light, dark, or empty for land both fight over |
| How good and how common each rarity is | `rarities/` |
| All fighters, casters, swarms or bosses at once | `enemies/roles/` |
| One creature | its file, under "Compared to its role" |
| All plate, leather or cloth at once | `items/armor/weights/` |
| One weapon, potion, food or ring, in every region | its file in `items/` |
| Gathering time, tools, yields and how long things take to return | `harvest/` |
| A region's level, colors, trees, rocks or towns | `regions/<name>/region.tres` |
| The look of a spell: its bolts, hits and landing | `effects/themes/` |
| Sparks, smoke, leaves, rain and other small flying things | `effects/bursts/` |
| The name and text of a stat, such as armor | `stats/`. Its icon has the same name in `art/stats/` |
| Light, fog and colors of the day, the cave or a region | `moods/` |
| Names, jobs and small stories of people | `people.tres` |
| The first and last pages of the story | `story/story.tres` |
| The story of one region: who tells it, every step, goals and rewards | `story/chapters/` |
| What the boss quest of a region says | `Story` in its `region.tres` |
| The pages "How to play" and "Lore" of the encyclopedia | `codex/` |
| Chance of legendaries from elites | `balance.tres`, the group "Loot chances" |

## Adding

| To add | Make a file in | Good to know |
| --- | --- | --- |
| Weapon, armor, ring, potion, food | the folders of `items/` | One file gives you the item in every region. "Where to get it" holds the shops, the workplace and the ingredients |
| Snare | `items/companions/` | Duplicate one. `Power` is the chance to catch a creature that is almost beaten |
| One single item | `items/` | Use an `ItemData`, as in `items/starting/`. Put it in a shop with "Starter Stock" of a station, or in a chest in `world/dungeon/chest_loot.gd` |
| Material | `items/materials/` | Point `Material` at one that regions have, or add a new name and color to every region |
| Legendary item | `items/legendary/` | Pick an item type, a region, a power from `powers/`, and who has it |
| Step of the main story | the list `Steps` in `story/chapters/<region>.tres` | It follows the step above it. Pick a goal, such as Wear, Wield, Kill or Explore. The journal, arrow and map follow on their own |
| Page of the encyclopedia | `codex/` | Everything else in the game gets its page on its own. `Known After` hides it until a quest is finished |
| Mob or animal | `regions/<name>/mobs/` or `animals/` | Pick a role. It gets its own hunting quest |
| Area inside a region | the list `Areas` in `region.tres` | A name, a place from -1 to 1 within the region, a kind of land, and the creature it is known for |
| Soldier | `factions/<side>/soldiers/` | Pick a role. Patrols and garrisons use all of them in turn |
| Island | `regions/` | Like a region, with `Is Island` on and a settlement with `Has Harbor`, so ferries go there |
| Spell | `abilities/` | Pick an effect, the level it is learned at, a `Theme` for its look and a `Move` for the hero |
| Quest | `quests/tasks/` | Leave `Regions` empty for everywhere. `{target}` becomes the name of what is asked for |
| Shop or workplace | `stations/` | Then name its id in the items it sells or makes |
| Something to gather | `harvest/` | It gives an item type, so add that first |
| Region | `regions/` | Duplicate a whole region folder. Give it its own id (the same as the folder), levels, center, creature ids and town names. Its center has to touch its neighbors, so roads can reach it |

## Names used in the files

- Materials: wood, stone, metal, gem, herb, fruit, meat, hide, cloth, essence
- Stations: general, weapons, armor, smith, workbench, jeweler, alchemist, cook
- Roles: fighter, fast, tank, caster, swarm, calm, shy, boss, captain
- Boss attacks: slam, nova, volley, charge, summon
- Models of items: the files in `models/items/`, set as `Shape`. Their pictures are taken by the game. Set `Icon` to use any other picture instead
- Look of the UI: copy a file in `ui_skins/`, give it a new `id` and name, and change its colors. It appears in the Esc menu on its own
- Pictures on abilities: the files in `art/abilities/`, set as `Glyph` in the ability file
- Models of creatures: the files in `models/creatures/`, set as `Look` in the mob file. `Color` paints it
- Trees and resources: the files in `models/nature/`, set as `Tree` in a region or `Look` in `data/harvest/`
- Movements of the hero, for `Move` of a weapon or ability: the actions in `models/people/human.glb`, such as slash, stab, chop, smash, shoot, throw, cast, raise, leap, slam and spin
- How the models are made, and how to add one: `models/README.md`. Pictures on abilities and frames: `art/README.md`
- Shapes of the frames, orbs and ornaments: `ui/style/ui_art.gd`

## Still in code

New kinds of behavior, such as a new spell effect (`player/casting.gd`), a new boss attack (`enemies/boss_attacks.gd`) or a new way to fight (`enemies/enemy.gd`). The starting cave is drawn in `world/dungeon/dungeon_map.gd`.
