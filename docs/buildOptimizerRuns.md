# Build optimizer runs

Results of two batches of 100 optimizer runs each (November 2026), made to find the strongest builds the
optimizer can put together with realistic gear. Every score is the build's Combined DPS as Path of Building
calculates it, with the main skill's minions included for minion skills.

How the optimizer works and what it cannot see is described in the [build optimizer guide](buildOptimizer.md).

## Contents

- [Settings](#settings)
- [Best builds overall](#best-builds-overall)
- [What the search options changed](#what-the-search-options-changed)
- [First batch](#first-batch)
- [Second batch](#second-batch)
- [Survivability runs](#survivability-runs)
- [Tankiest builds](#tankiest-builds)
- [Damage builds with approximations](#damage-builds-with-approximations)
- [Runs on the full engine](#runs-on-the-full-engine)
- [Skills from items and the tree](#skills-from-items-and-the-tree)
- [Skills from the never-tried screen](#skills-from-the-never-tried-screen)
- [Unrun skills batch (December 2026)](#unrun-skills-batch-december-2026)
- [Caveats](#caveats)

## Settings

All runs use obtainable rather than perfect gear:

| Setting | Value | Option |
|---|---|---|
| Character level | 92 | `--level 92` |
| Affix rolls | 60% of each range | `--roll 0.6` |
| Highest affix level | 75 | `--item-level 75` |
| Conditions | sustained buffs assumed | `--assume sustained` |

Each batch ran in two stages:

1. **Screen**: a quick rares-only run of many class, ascendancy and skill combinations
   (`--rounds 1 --no-uniques --tree-width 1`), to find the promising ones.
2. **Full run**: the best combinations from the screen with the default search, rares first and then uniques.
   Some leaders were also run with `--rounds 3` and `--thorough`.

Any run can be repeated from the command line, for example the best build:

```
python OptimizeBuild.py --class Witch --ascendancy "Blood Mage" --skill "Hexblast" --level 92 --roll 0.6 --item-level 75 --assume sustained --unique-variants
```

## Best builds overall

The best full run of every build, with uniques, across both batches.

| # | Class / Ascendancy | Skill | Rares only | With uniques | Run |
|---:|---|---|---:|---:|---|
| 1 | Witch / Blood Mage | Hexblast | 90.8M | **164.4M** | second batch, `bloodmage_hexblast` |
| 2 | Witch / Blood Mage | Comet | 60.6M | **84.1M** | second batch, `bloodmage_comet_r3_thorough` |
| 3 | Witch / Infernalist | Comet | 39.6M | **74.2M** | second batch, `infernalist_comet_uv` |
| 4 | Witch / Blood Mage | Ember Fusillade | 56.1M | **73.3M** | first batch, `bloodmage_emberfusillade_r3` |
| 5 | Warrior / Titan | Hammer of the Gods | 36.5M | **67.2M** | second batch, `titan_hammerofthegods` |
| 6 | Witch / Blood Mage | Firestorm | 36.1M | **58.5M** | second batch, `bloodmage_firestorm_uv` |
| 7 | Witch / Lich | Hexblast | 43.6M | **56.5M** | second batch, `lich_hexblast_r3` |
| 8 | Warrior / Smith of Kitava | Hammer of the Gods | 23.4M | **52.2M** | second batch, `smithofkitava_hammerofthegods_r3` |
| 9 | Sorceress / Stormweaver | Comet | 14.2M | **47.1M** | second batch, `stormweaver_comet_uv` |
| 10 | Warrior / Warbringer | Hammer of the Gods | 21.0M | **47.1M** | second batch, `warbringer_hammerofthegods` |
| 11 | Witch / Infernalist | Ember Fusillade | 33.9M | **45.6M** | first batch, `infernalist_emberfusillade` |
| 12 | Ranger / Deadeye | Rain of Arrows | 21.5M | **35.6M** | first batch, `deadeye_rainofarrows_r3` |
| 13 | Witch / Blood Mage | Arc | 24.0M | **35.4M** | first batch, `bloodmage_arc_r3` |
| 14 | Sorceress / Disciple of Varashta | Firestorm | 20.3M | **33.3M** | second batch, `discipleofvarashta_firestorm` |
| 15 | Warrior / Smith of Kitava | Supercharged Slam | 11.7M | **32.6M** | second batch, `smithofkitava_superchargedslam` |
| 16 | Sorceress / Chronomancer | Firestorm | 19.8M | **32.6M** | second batch, `chronomancer_firestorm` |
| 17 | Sorceress / Disciple of Varashta | Comet | 14.1M | **32.0M** | second batch, `discipleofvarashta_comet` |
| 18 | Witch / Lich | Skeletal Sniper | 17.0M | **31.4M** | second batch, `lich_skeletalsniper` |
| 19 | Sorceress / Chronomancer | Comet | 14.2M | **31.3M** | second batch, `chronomancer_comet` |
| 20 | Witch / Blood Mage | Fireball | 22.6M | **29.7M** | first batch, `bloodmage_fireball` |
| 21 | Sorceress / Chronomancer | Ember Fusillade | 16.3M | **29.3M** | second batch, `chronomancer_emberfusillade` |
| 22 | Witch / Infernalist | Firestorm | 22.0M | **29.3M** | first batch, `infernalist_firestorm` |
| 23 | Witch / Blood Mage | Essence Drain | 15.0M | **29.3M** | first batch, `bloodmage_essencedrain` |
| 24 | Ranger / Pathfinder | Rain of Arrows | 17.3M | **27.6M** | first batch, `pathfinder_rainofarrows` |
| 25 | Sorceress / Stormweaver | Firestorm | 20.6M | **27.1M** | first batch, `stormweaver_firestorm` |
| 26 | Witch / Infernalist | Skeletal Sniper | 15.7M | **24.5M** | second batch, `infernalist_skeletalsniper` |
| 27 | Sorceress / Stormweaver | Ember Fusillade | 18.2M | **23.9M** | first batch, `stormweaver_emberfusillade_r3` |
| 28 | Sorceress / Disciple of Varashta | Ember Fusillade | 16.3M | **21.4M** | second batch, `discipleofvarashta_emberfusillade` |
| 29 | Mercenary / Tactician | Plasma Blast | 11.4M | **17.9M** | second batch, `tactician_plasmablast` |
| 30 | Witch / Abyssal Lich | Skeletal Frost Mage | 9.1M | **16.2M** | second batch, `abyssallich_skeletalfrostmage` |
| 31 | Monk / Acolyte of Chayula | Falling Thunder | 11.1M | **16.0M** | second batch, `acolyteofchayula_fallingthunder` |
| 32 | Monk / Acolyte of Chayula | Ice Strike | 11.1M | **15.8M** | second batch, `acolyteofchayula_icestrike` |
| 33 | Mercenary / Tactician | Armour Piercing Rounds | 8.7M | **15.2M** | second batch, `tactician_armourpiercingrounds` |
| 34 | Witch / Lich | Essence Drain | 7.9M | **13.4M** | first batch, `lich_essencedrain_r3` |
| 35 | Sorceress / Stormweaver | Frostbolt | 10.1M | **13.2M** | first batch, `stormweaver_frostbolt` |
| 36 | Sorceress / Disciple of Varashta | Frostbolt | 9.2M | **13.0M** | second batch, `discipleofvarashta_frostbolt` |
| 37 | Monk / Invoker | Falling Thunder | 8.0M | **12.0M** | first batch, `invoker_fallingthunder` |
| 38 | Monk / Invoker | Ice Strike | 7.6M | **11.7M** | first batch, `invoker_icestrike` |

### The best build: Blood Mage Hexblast

164.4M DPS with uniques (90.8M rares only). The December unrun-skills batch later produced a higher score (Hand of Chayula
193.15M at level 95, a trigger build), see [Unrun skills batch](#unrun-skills-batch-december-2026).

- **Supports**: Considered Casting, Rakiata's Flow, Concentrated Area, Deliberation, Elemental Focus
- **Uniques**: Trenchtimbre, Mageblood, Prism of Belief (Hexblast), Voices (4 Sinister Sockets)
- **Keystones**: Eldritch Battery
- **Other skills**: Despair with Heightened Curse, Archmage, Elemental Conflux, and Soul Offering and Freezing Mark cast from the second weapon set
- **Rares**: a Dueling Wand and a Focus stacked with spell levels, increased spell and lightning damage and cast speed

## What the search options changed

### Unique versions

Leaders of the first batch were run again in the second batch with **Unique versions** on (suffix `_uv`).

| Build | Without | With Unique versions | Change |
|---|---:|---:|---:|
| Blood Mage Comet | 72.2M | 84.1M | +16% |
| Infernalist Comet | 64.9M | 74.2M | +14% |
| Blood Mage Ember Fusillade | 73.1M | 73.1M | +0% |
| Blood Mage Firestorm | 46.5M | 58.5M | +26% |
| Stormweaver Comet | 43.8M | 47.1M | +8% |
| Infernalist Ember Fusillade | 45.6M | 45.6M | +0% |
| Deadeye Rain of Arrows | 33.6M | 34.4M | +2% |
| Blood Mage Arc | 32.8M | 32.8M | +0% |

Nearly all of the gain comes from **Prism of Belief** in the version for the build's own main skill. Without the
option only the version the unique database selects is tried. Builds whose skill has no helpful Prism version
did not change. **Voices** in its *4 Sinister Sockets* version was picked in every build that used Voices.

### More rounds and the thorough search

Each run compared with the default search of the same build in the same batch.

| Batch | Run | Rares only | vs default | With uniques | vs default |
|---|---|---:|---:|---:|---:|
| First batch | `bloodmage_emberfusillade_r3` | 56.1M | +1.4% | 73.3M | +0.4% |
| First batch | `bloodmage_comet_r3` | 60.6M | +21.4% | 73.1M | +1.2% |
| First batch | `infernalist_comet_r3` | 52.6M | +32.7% | 64.9M | +0.1% |
| First batch | `bloodmage_firestorm_r3` | 36.9M | +2.4% | 47.1M | +1.2% |
| First batch | `infernalist_emberfusillade_r3` | 34.2M | +1.0% | 45.4M | -0.4% |
| First batch | `deadeye_rainofarrows_r3` | 21.5M | +1.8% | 35.6M | +6.0% |
| First batch | `bloodmage_arc_r3` | 24.0M | +18.8% | 35.4M | +7.6% |
| First batch | `bloodmage_fireball_r3` | 22.6M | +0.0% | 29.6M | -0.1% |
| First batch | `infernalist_firestorm_r3` | 22.3M | +1.4% | 29.3M | +0.0% |
| First batch | `bloodmage_essencedrain_r3` | 16.3M | +9.0% | 25.7M | -12.1% |
| First batch | `stormweaver_emberfusillade_r3` | 18.2M | +0.0% | 23.9M | +0.8% |
| First batch | `lich_essencedrain_r3` | 7.9M | +5.9% | 13.4M | +7.0% |
| First batch | `invoker_icestrike_r3` | 8.0M | +4.6% | 11.7M | -0.6% |
| Second batch | `bloodmage_hexblast_r3` | 97.1M | +6.9% | 164.3M | -0.1% |
| Second batch | `bloodmage_hexblast_r3_thorough` | 97.1M | +6.9% | 164.3M | -0.1% |
| Second batch | `bloodmage_comet_r3_thorough` | 60.6M | +21.4% | 84.1M | +0.0% |
| Second batch | `bloodmage_emberfusillade_r3_thorough` | 56.1M | +1.4% | 73.3M | +0.4% |
| Second batch | `titan_hammerofthegods_r3` | 37.2M | +1.9% | 67.1M | -0.1% |
| Second batch | `lich_hexblast_r3` | 43.6M | +0.6% | 56.5M | +0.2% |
| Second batch | `smithofkitava_hammerofthegods_r3` | 23.4M | +22.1% | 52.2M | +2.1% |

More rounds or the thorough search often found a better rare-only build (up to +33%), but once uniques were added
most results stayed within 2% of the default search, between -12% and +8% at the extremes. The default settings
already get close to what the search can find.

## First batch

The Unique versions option was not available yet, so only the default version of each unique was tried.

### Screen (69 runs, rares only)

| # | Class / Ascendancy | Skill | DPS |
|---:|---|---|---:|
| 1 | Witch / Blood Mage | Ember Fusillade | 26.6M |
| 2 | Witch / Blood Mage | Firestorm | 23.1M |
| 3 | Witch / Infernalist | Ember Fusillade | 22.7M |
| 4 | Witch / Blood Mage | Comet | 22.4M |
| 5 | Witch / Infernalist | Comet | 22.2M |
| 6 | Witch / Infernalist | Firestorm | 19.5M |
| 7 | Sorceress / Stormweaver | Ember Fusillade | 11.7M |
| 8 | Ranger / Deadeye | Rain of Arrows | 9.9M |
| 9 | Sorceress / Stormweaver | Firestorm | 9.8M |
| 10 | Sorceress / Stormweaver | Comet | 8.5M |
| 11 | Ranger / Pathfinder | Rain of Arrows | 8.2M |
| 12 | Witch / Blood Mage | Arc | 7.7M |
| 13 | Sorceress / Stormweaver | Frostbolt | 7.5M |
| 14 | Sorceress / Chronomancer | Frostbolt | 7.2M |
| 15 | Witch / Blood Mage | Fireball | 7.1M |
| 16 | Witch / Blood Mage | Essence Drain | 6.7M |
| 17 | Witch / Infernalist | Fireball | 6.1M |
| 18 | Sorceress / Stormweaver | Arc | 5.8M |
| 19 | Witch / Blood Mage | Ball Lightning | 5.7M |
| 20 | Monk / Invoker | Falling Thunder | 5.4M |
| 21 | Monk / Invoker | Ice Strike | 5.3M |
| 22 | Sorceress / Stormweaver | Ice Nova | 4.9M |
| 23 | Sorceress / Chronomancer | Ice Nova | 4.6M |
| 24 | Witch / Lich | Essence Drain | 4.6M |
| 25 | Monk / Martial Artist | Falling Thunder | 4.6M |
| 26 | Monk / Martial Artist | Ice Strike | 4.4M |
| 27 | Warrior / Titan | Sunder | 4.2M |
| 28 | Monk / Invoker | Storm Wave | 4.2M |
| 29 | Sorceress / Stormweaver | Fireball | 4.2M |
| 30 | Witch / Blood Mage | Spark | 4.0M |
| 31 | Warrior / Warbringer | Sunder | 3.8M |
| 32 | Monk / Martial Artist | Storm Wave | 3.6M |
| 33 | Huntress / Amazon | Fangs of Frost | 3.6M |
| 34 | Mercenary / Gemling Legionnaire | High Velocity Rounds | 3.5M |
| 35 | Witch / Abyssal Lich | Essence Drain | 3.5M |
| 36 | Sorceress / Stormweaver | Ball Lightning | 3.1M |
| 37 | Ranger / Deadeye | Ice Shot | 3.1M |
| 38 | Monk / Invoker | Tempest Flurry | 3.0M |
| 39 | Sorceress / Stormweaver | Spark | 2.9M |
| 40 | Mercenary / Witchhunter | High Velocity Rounds | 2.8M |
| 41 | Huntress / Ritualist | Fangs of Frost | 2.8M |
| 42 | Monk / Martial Artist | Tempest Flurry | 2.6M |
| 43 | Ranger / Deadeye | Lightning Arrow | 2.6M |
| 44 | Huntress / Amazon | Lightning Spear | 2.4M |
| 45 | Ranger / Pathfinder | Ice Shot | 2.4M |
| 46 | Ranger / Pathfinder | Lightning Arrow | 2.2M |
| 47 | Huntress / Amazon | Twister | 2.1M |
| 48 | Warrior / Titan | Boneshatter | 2.1M |
| 49 | Warrior / Warbringer | Boneshatter | 2.1M |
| 50 | Ranger / Deadeye | Tornado Shot | 2.0M |
| 51 | Huntress / Ritualist | Lightning Spear | 1.8M |
| 52 | Ranger / Pathfinder | Tornado Shot | 1.6M |
| 53 | Mercenary / Gemling Legionnaire | Explosive Shot | 1.6M |
| 54 | Mercenary / Gemling Legionnaire | Hailstorm Rounds | 1.5M |
| 55 | Huntress / Amazon | Explosive Spear | 1.4M |
| 56 | Druid / Oracle | Volcano | 1.4M |
| 57 | Huntress / Ritualist | Twister | 1.4M |
| 58 | Mercenary / Witchhunter | Explosive Shot | 1.4M |
| 59 | Mercenary / Witchhunter | Hailstorm Rounds | 1.3M |
| 60 | Huntress / Ritualist | Explosive Spear | 1.1M |
| 61 | Druid / Shaman | Volcano | 1.1M |
| 62 | Warrior / Titan | Earthquake | 959,209 |
| 63 | Warrior / Warbringer | Earthquake | 959,209 |
| 64 | Mercenary / Gemling Legionnaire | Galvanic Shards | 365,770 |
| 65 | Mercenary / Witchhunter | Galvanic Shards | 318,369 |
| 66 | Warrior / Titan | Rolling Slam | 195,316 |
| 67 | Warrior / Warbringer | Rolling Slam | 171,263 |
| 68 | Druid / Oracle | Tornado | 153,922 |
| 69 | Druid / Shaman | Tornado | 152,883 |

### Full runs (31 runs)

| # | Run | Class / Ascendancy | Skill | Extra options | Rares only | With uniques |
|---:|---|---|---|---|---:|---:|
| 1 | `bloodmage_emberfusillade_r3` | Witch / Blood Mage | Ember Fusillade | `--rounds 3` | 56.1M | 73.3M |
| 2 | `bloodmage_comet_r3` | Witch / Blood Mage | Comet | `--rounds 3` | 60.6M | 73.1M |
| 3 | `bloodmage_emberfusillade` | Witch / Blood Mage | Ember Fusillade | – | 55.3M | 73.1M |
| 4 | `bloodmage_comet` | Witch / Blood Mage | Comet | – | 49.9M | 72.2M |
| 5 | `infernalist_comet_r3` | Witch / Infernalist | Comet | `--rounds 3` | 52.6M | 64.9M |
| 6 | `infernalist_comet` | Witch / Infernalist | Comet | – | 39.6M | 64.9M |
| 7 | `bloodmage_firestorm_r3` | Witch / Blood Mage | Firestorm | `--rounds 3` | 36.9M | 47.1M |
| 8 | `bloodmage_firestorm` | Witch / Blood Mage | Firestorm | – | 36.1M | 46.5M |
| 9 | `infernalist_emberfusillade` | Witch / Infernalist | Ember Fusillade | – | 33.9M | 45.6M |
| 10 | `infernalist_emberfusillade_r3` | Witch / Infernalist | Ember Fusillade | `--rounds 3` | 34.2M | 45.4M |
| 11 | `stormweaver_comet` | Sorceress / Stormweaver | Comet | – | 14.2M | 43.8M |
| 12 | `deadeye_rainofarrows_r3` | Ranger / Deadeye | Rain of Arrows | `--rounds 3` | 21.5M | 35.6M |
| 13 | `bloodmage_arc_r3` | Witch / Blood Mage | Arc | `--rounds 3` | 24.0M | 35.4M |
| 14 | `deadeye_rainofarrows` | Ranger / Deadeye | Rain of Arrows | – | 21.1M | 33.6M |
| 15 | `bloodmage_arc` | Witch / Blood Mage | Arc | – | 20.2M | 32.8M |
| 16 | `bloodmage_fireball` | Witch / Blood Mage | Fireball | – | 22.6M | 29.7M |
| 17 | `bloodmage_fireball_r3` | Witch / Blood Mage | Fireball | `--rounds 3` | 22.6M | 29.6M |
| 18 | `infernalist_firestorm` | Witch / Infernalist | Firestorm | – | 22.0M | 29.3M |
| 19 | `infernalist_firestorm_r3` | Witch / Infernalist | Firestorm | `--rounds 3` | 22.3M | 29.3M |
| 20 | `bloodmage_essencedrain` | Witch / Blood Mage | Essence Drain | – | 15.0M | 29.3M |
| 21 | `pathfinder_rainofarrows` | Ranger / Pathfinder | Rain of Arrows | – | 17.3M | 27.6M |
| 22 | `stormweaver_firestorm` | Sorceress / Stormweaver | Firestorm | – | 20.6M | 27.1M |
| 23 | `bloodmage_essencedrain_r3` | Witch / Blood Mage | Essence Drain | `--rounds 3` | 16.3M | 25.7M |
| 24 | `stormweaver_emberfusillade_r3` | Sorceress / Stormweaver | Ember Fusillade | `--rounds 3` | 18.2M | 23.9M |
| 25 | `stormweaver_emberfusillade` | Sorceress / Stormweaver | Ember Fusillade | – | 18.2M | 23.7M |
| 26 | `lich_essencedrain_r3` | Witch / Lich | Essence Drain | `--rounds 3` | 7.9M | 13.4M |
| 27 | `stormweaver_frostbolt` | Sorceress / Stormweaver | Frostbolt | – | 10.1M | 13.2M |
| 28 | `lich_essencedrain` | Witch / Lich | Essence Drain | – | 7.5M | 12.5M |
| 29 | `invoker_fallingthunder` | Monk / Invoker | Falling Thunder | – | 8.0M | 12.0M |
| 30 | `invoker_icestrike` | Monk / Invoker | Ice Strike | – | 7.6M | 11.7M |
| 31 | `invoker_icestrike_r3` | Monk / Invoker | Ice Strike | `--rounds 3` | 8.0M | 11.7M |

<details><summary>Supports, uniques and keystones of each full run</summary>

| Run | Supports | Uniques | Keystones |
|---|---|---|---|
| `bloodmage_emberfusillade_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | Eldritch Battery |
| `bloodmage_comet_r3` | Living Lightning II, Minion Pact II, Elemental Focus, Concentrated Area, Considered Casting | Mageblood, Voices | Eldritch Battery |
| `bloodmage_emberfusillade` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | Eldritch Battery |
| `bloodmage_comet` | Living Lightning II, Minion Pact II, Elemental Focus, Concentrated Area, Considered Casting | Mageblood, Voices | Eldritch Battery |
| `infernalist_comet_r3` | Living Lightning II, Minion Pact II, Scouring Flame, Concentrated Area, Considered Casting | Blood Price, Kalandra's Touch, Mageblood, Voices | - |
| `infernalist_comet` | Living Lightning II, Minion Pact II, Scouring Flame, Concentrated Area, Considered Casting | Blood Price, Mageblood, Voices | - |
| `bloodmage_firestorm_r3` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Ingenuity, Voices | Wildsurge Incantation |
| `bloodmage_firestorm` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Ingenuity, Voices | Wildsurge Incantation |
| `infernalist_emberfusillade` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | Eldritch Battery |
| `infernalist_emberfusillade_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | Eldritch Battery |
| `stormweaver_comet` | Cold Mastery, Rakiata's Flow, Concentrated Area, Considered Casting, Elemental Focus | Atsak's Sight, Plaguefinger, Mageblood, Voices | - |
| `deadeye_rainofarrows_r3` | Zerphi's Infamy, Rakiata's Flow, Concentrated Area, Hourglass, Elemental Armament II | Runeseeker's Call, Irongrasp, Wake of Destruction, Mageblood, Voices | - |
| `bloodmage_arc_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Considered Casting | Trenchtimbre, Ingenuity, Voices | Eldritch Battery |
| `deadeye_rainofarrows` | Zerphi's Infamy, Rakiata's Flow, Concentrated Area, Hourglass, Elemental Armament II | Runeseeker's Call, Blood Price, Irongrasp, Wake of Destruction, Mageblood, Voices | - |
| `bloodmage_arc` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Considered Casting | Trenchtimbre, Ingenuity, Voices | Eldritch Battery |
| `bloodmage_fireball` | Living Lightning II, Minion Pact II, Rakiata's Flow, Deliberation, Considered Casting | Mageblood, Voices | Eldritch Battery |
| `bloodmage_fireball_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Deliberation, Considered Casting | Mageblood, Voices | Eldritch Battery |
| `infernalist_firestorm` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Mageblood, Voices | Wildsurge Incantation |
| `infernalist_firestorm_r3` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Mageblood, Voices | Wildsurge Incantation |
| `bloodmage_essencedrain` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Trenchtimbre, Mageblood, Voices | Eldritch Battery |
| `pathfinder_rainofarrows` | Zerphi's Infamy, Rakiata's Flow, Concentrated Area, Hourglass, Elemental Armament II | Runeseeker's Call, Blood Price, Irongrasp, Wake of Destruction, Mageblood, Voices | - |
| `stormweaver_firestorm` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Mageblood, Voices | Eldritch Battery, Wildsurge Incantation |
| `bloodmage_essencedrain_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Trenchtimbre, Mageblood, Voices | Eldritch Battery |
| `stormweaver_emberfusillade_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | - |
| `stormweaver_emberfusillade` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices | - |
| `lich_essencedrain_r3` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Trenchtimbre, Mageblood, Voices | Eldritch Battery |
| `stormweaver_frostbolt` | Elemental Focus, Rakiata's Flow, Concentrated Area, Inexorable Critical I, Deliberation | Mageblood, Voices | - |
| `lich_essencedrain` | Living Lightning II, Minion Pact II, Rakiata's Flow, Considered Casting, Deliberation | Trenchtimbre, Mageblood, Voices | Eldritch Battery |
| `invoker_fallingthunder` | Rakiata's Flow, Zerphi's Infamy, Hit and Run, Aftershock II, Concentrated Area | Collapsing Horizon, Wake of Destruction, Mageblood, Voices | - |
| `invoker_icestrike` | Rakiata's Flow, Zerphi's Infamy, Hit and Run, Concentrated Area, Elemental Armament II | Wake of Destruction, Mageblood, Voices | Chaos Inoculation |
| `invoker_icestrike_r3` | Rakiata's Flow, Zerphi's Infamy, Hit and Run, Concentrated Area, Elemental Armament II | Wake of Destruction, Mageblood, Voices | Chaos Inoculation |

</details>

## Second batch

New combinations, more rounds and the thorough search for the leaders, and every full run with **Unique versions** on (`--unique-variants`).

### Screen (65 runs, rares only)

| # | Class / Ascendancy | Skill | DPS |
|---:|---|---|---:|
| 1 | Witch / Blood Mage | Hexblast | 37.2M |
| 2 | Witch / Lich | Hexblast | 23.7M |
| 3 | Warrior / Titan | Hammer of the Gods | 14.9M |
| 4 | Warrior / Smith of Kitava | Hammer of the Gods | 14.2M |
| 5 | Warrior / Warbringer | Hammer of the Gods | 14.2M |
| 6 | Sorceress / Chronomancer | Ember Fusillade | 11.5M |
| 7 | Sorceress / Disciple of Varashta | Ember Fusillade | 11.0M |
| 8 | Sorceress / Chronomancer | Firestorm | 9.5M |
| 9 | Sorceress / Disciple of Varashta | Firestorm | 9.5M |
| 10 | Witch / Infernalist | Skeletal Sniper | 9.3M |
| 11 | Witch / Lich | Skeletal Sniper | 9.0M |
| 12 | Sorceress / Chronomancer | Comet | 8.1M |
| 13 | Sorceress / Disciple of Varashta | Comet | 8.0M |
| 14 | Sorceress / Disciple of Varashta | Frostbolt | 6.7M |
| 15 | Witch / Abyssal Lich | Skeletal Frost Mage | 6.5M |
| 16 | Monk / Acolyte of Chayula | Falling Thunder | 6.0M |
| 17 | Mercenary / Tactician | Plasma Blast | 5.6M |
| 18 | Warrior / Smith of Kitava | Supercharged Slam | 5.5M |
| 19 | Warrior / Titan | Supercharged Slam | 5.4M |
| 20 | Warrior / Warbringer | Supercharged Slam | 5.4M |
| 21 | Sorceress / Chronomancer | Arc | 5.3M |
| 22 | Sorceress / Disciple of Varashta | Arc | 5.3M |
| 23 | Monk / Acolyte of Chayula | Ice Strike | 5.3M |
| 24 | Mercenary / Tactician | Armour Piercing Rounds | 5.1M |
| 25 | Druid / Oracle | Thunderstorm | 4.6M |
| 26 | Monk / Acolyte of Chayula | Storm Wave | 4.4M |
| 27 | Sorceress / Disciple of Varashta | Fireball | 3.9M |
| 28 | Druid / Shaman | Thunderstorm | 3.7M |
| 29 | Witch / Blood Mage | Bonestorm | 3.2M |
| 30 | Monk / Acolyte of Chayula | Tempest Flurry | 3.2M |
| 31 | Druid / Oracle | Wing Blast | 3.1M |
| 32 | Mercenary / Tactician | High Velocity Rounds | 2.8M |
| 33 | Sorceress / Disciple of Varashta | Spark | 2.7M |
| 34 | Witch / Lich | Bonestorm | 2.7M |
| 35 | Huntress / Spirit Walker | Fangs of Frost | 2.6M |
| 36 | Warrior / Smith of Kitava | Boneshatter | 2.6M |
| 37 | Warrior / Titan | Volcanic Fissure | 2.5M |
| 38 | Druid / Shaman | Wing Blast | 2.4M |
| 39 | Huntress / Amazon | Whirlwind Lance | 2.4M |
| 40 | Warrior / Smith of Kitava | Volcanic Fissure | 2.3M |
| 41 | Druid / Oracle | Fury of the Mountain | 2.2M |
| 42 | Warrior / Warbringer | Volcanic Fissure | 2.2M |
| 43 | Ranger / Deadeye | Shockchain Arrow | 1.9M |
| 44 | Huntress / Spirit Walker | Lightning Spear | 1.9M |
| 45 | Huntress / Spirit Walker | Whirlwind Lance | 1.8M |
| 46 | Druid / Shaman | Fury of the Mountain | 1.7M |
| 47 | Warrior / Titan | Earthshatter | 1.7M |
| 48 | Huntress / Spirit Walker | Twister | 1.6M |
| 49 | Monk / Acolyte of Chayula | Killing Palm | 1.6M |
| 50 | Warrior / Smith of Kitava | Earthshatter | 1.5M |
| 51 | Warrior / Warbringer | Earthshatter | 1.5M |
| 52 | Sorceress / Disciple of Varashta | Lightning Conduit | 1.4M |
| 53 | Sorceress / Stormweaver | Lightning Conduit | 1.4M |
| 54 | Mercenary / Tactician | Explosive Shot | 1.4M |
| 55 | Mercenary / Tactician | Hailstorm Rounds | 1.3M |
| 56 | Huntress / Amazon | Storm Lance | 1.3M |
| 57 | Huntress / Amazon | Spear of Solaris | 1.2M |
| 58 | Huntress / Spirit Walker | Explosive Spear | 1.1M |
| 59 | Huntress / Spirit Walker | Storm Lance | 990,317 |
| 60 | Warrior / Smith of Kitava | Forge Hammer | 892,146 |
| 61 | Monk / Acolyte of Chayula | Tempest Bell | 853,077 |
| 62 | Ranger / Deadeye | Spiral Volley | 692,730 |
| 63 | Ranger / Deadeye | Stormcaller Arrow | 567,123 |
| 64 | Mercenary / Tactician | Permafrost Bolts | 380,104 |
| 65 | Witch / Infernalist | Raging Spirits | 277,718 |

### Full runs (35 runs)

| # | Run | Class / Ascendancy | Skill | Extra options | Rares only | With uniques |
|---:|---|---|---|---|---:|---:|
| 1 | `bloodmage_hexblast` | Witch / Blood Mage | Hexblast | `--unique-variants` | 90.8M | 164.4M |
| 2 | `bloodmage_hexblast_r3` | Witch / Blood Mage | Hexblast | `--unique-variants` `--rounds 3` | 97.1M | 164.3M |
| 3 | `bloodmage_hexblast_r3_thorough` | Witch / Blood Mage | Hexblast | `--unique-variants` `--rounds 3` `--thorough` | 97.1M | 164.3M |
| 4 | `bloodmage_comet_r3_thorough` | Witch / Blood Mage | Comet | `--unique-variants` `--rounds 3` `--thorough` | 60.6M | 84.1M |
| 5 | `bloodmage_comet_uv` | Witch / Blood Mage | Comet | `--unique-variants` | 49.9M | 84.1M |
| 6 | `infernalist_comet_uv` | Witch / Infernalist | Comet | `--unique-variants` | 39.6M | 74.2M |
| 7 | `bloodmage_emberfusillade_r3_thorough` | Witch / Blood Mage | Ember Fusillade | `--unique-variants` `--rounds 3` `--thorough` | 56.1M | 73.3M |
| 8 | `bloodmage_emberfusillade_uv` | Witch / Blood Mage | Ember Fusillade | `--unique-variants` | 55.3M | 73.1M |
| 9 | `titan_hammerofthegods` | Warrior / Titan | Hammer of the Gods | `--unique-variants` | 36.5M | 67.2M |
| 10 | `titan_hammerofthegods_r3` | Warrior / Titan | Hammer of the Gods | `--unique-variants` `--rounds 3` | 37.2M | 67.1M |
| 11 | `bloodmage_firestorm_uv` | Witch / Blood Mage | Firestorm | `--unique-variants` | 36.1M | 58.5M |
| 12 | `lich_hexblast_r3` | Witch / Lich | Hexblast | `--unique-variants` `--rounds 3` | 43.6M | 56.5M |
| 13 | `lich_hexblast` | Witch / Lich | Hexblast | `--unique-variants` | 43.3M | 56.4M |
| 14 | `smithofkitava_hammerofthegods_r3` | Warrior / Smith of Kitava | Hammer of the Gods | `--unique-variants` `--rounds 3` | 23.4M | 52.2M |
| 15 | `smithofkitava_hammerofthegods` | Warrior / Smith of Kitava | Hammer of the Gods | `--unique-variants` | 19.2M | 51.1M |
| 16 | `stormweaver_comet_uv` | Sorceress / Stormweaver | Comet | `--unique-variants` | 14.2M | 47.1M |
| 17 | `warbringer_hammerofthegods` | Warrior / Warbringer | Hammer of the Gods | `--unique-variants` | 21.0M | 47.1M |
| 18 | `infernalist_emberfusillade_uv` | Witch / Infernalist | Ember Fusillade | `--unique-variants` | 33.9M | 45.6M |
| 19 | `deadeye_rainofarrows_uv` | Ranger / Deadeye | Rain of Arrows | `--unique-variants` | 21.1M | 34.4M |
| 20 | `discipleofvarashta_firestorm` | Sorceress / Disciple of Varashta | Firestorm | `--unique-variants` | 20.3M | 33.3M |
| 21 | `bloodmage_arc_uv` | Witch / Blood Mage | Arc | `--unique-variants` | 20.2M | 32.8M |
| 22 | `smithofkitava_superchargedslam` | Warrior / Smith of Kitava | Supercharged Slam | `--unique-variants` | 11.7M | 32.6M |
| 23 | `chronomancer_firestorm` | Sorceress / Chronomancer | Firestorm | `--unique-variants` | 19.8M | 32.6M |
| 24 | `discipleofvarashta_comet` | Sorceress / Disciple of Varashta | Comet | `--unique-variants` | 14.1M | 32.0M |
| 25 | `lich_skeletalsniper` | Witch / Lich | Skeletal Sniper | `--unique-variants` | 17.0M | 31.4M |
| 26 | `chronomancer_comet` | Sorceress / Chronomancer | Comet | `--unique-variants` | 14.2M | 31.3M |
| 27 | `chronomancer_emberfusillade` | Sorceress / Chronomancer | Ember Fusillade | `--unique-variants` | 16.3M | 29.3M |
| 28 | `infernalist_skeletalsniper` | Witch / Infernalist | Skeletal Sniper | `--unique-variants` | 15.7M | 24.5M |
| 29 | `discipleofvarashta_emberfusillade` | Sorceress / Disciple of Varashta | Ember Fusillade | `--unique-variants` | 16.3M | 21.4M |
| 30 | `tactician_plasmablast` | Mercenary / Tactician | Plasma Blast | `--unique-variants` | 11.4M | 17.9M |
| 31 | `abyssallich_skeletalfrostmage` | Witch / Abyssal Lich | Skeletal Frost Mage | `--unique-variants` | 9.1M | 16.2M |
| 32 | `acolyteofchayula_fallingthunder` | Monk / Acolyte of Chayula | Falling Thunder | `--unique-variants` | 11.1M | 16.0M |
| 33 | `acolyteofchayula_icestrike` | Monk / Acolyte of Chayula | Ice Strike | `--unique-variants` | 11.1M | 15.8M |
| 34 | `tactician_armourpiercingrounds` | Mercenary / Tactician | Armour Piercing Rounds | `--unique-variants` | 8.7M | 15.2M |
| 35 | `discipleofvarashta_frostbolt` | Sorceress / Disciple of Varashta | Frostbolt | `--unique-variants` | 9.2M | 13.0M |

<details><summary>Supports, uniques and keystones of each full run</summary>

| Run | Supports | Uniques | Keystones |
|---|---|---|---|
| `bloodmage_hexblast` | Considered Casting, Rakiata's Flow, Concentrated Area, Deliberation, Elemental Focus | Trenchtimbre, Mageblood, Prism of Belief (Hexblast), Voices (4 Sinister Sockets) | Eldritch Battery |
| `bloodmage_hexblast_r3` | Considered Casting, Rakiata's Flow, Concentrated Area, Elemental Focus, Deliberation | Trenchtimbre, Mageblood, Prism of Belief (Hexblast), Voices (4 Sinister Sockets) | Eldritch Battery |
| `bloodmage_hexblast_r3_thorough` | Considered Casting, Rakiata's Flow, Concentrated Area, Elemental Focus, Deliberation | Trenchtimbre, Mageblood, Prism of Belief (Hexblast), Voices (4 Sinister Sockets) | Eldritch Battery |
| `bloodmage_comet_r3_thorough` | Living Lightning II, Minion Pact II, Elemental Focus, Concentrated Area, Considered Casting | Mageblood, Prism of Belief (Comet), Voices (4 Sinister Sockets) | Eldritch Battery |
| `bloodmage_comet_uv` | Living Lightning II, Minion Pact II, Elemental Focus, Concentrated Area, Considered Casting | Mageblood, Prism of Belief (Comet), Voices (4 Sinister Sockets) | Eldritch Battery |
| `infernalist_comet_uv` | Living Lightning II, Minion Pact II, Scouring Flame, Concentrated Area, Considered Casting | Blood Price, Mageblood, Prism of Belief (Comet), Voices (4 Sinister Sockets) | - |
| `bloodmage_emberfusillade_r3_thorough` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `bloodmage_emberfusillade_uv` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `titan_hammerofthegods` | Zerphi's Infamy, Deliberation, Concentrated Area, Inexorable Critical I, Uul-Netol's Embrace | Blood Price, Loreweave, Rondel of Fragility, Ming's Heart, Mageblood, Voices (4 Sinister Sockets) | - |
| `titan_hammerofthegods_r3` | Zerphi's Infamy, Deliberation, Concentrated Area, Inexorable Critical I, Uul-Netol's Embrace | Blood Price, Loreweave, Rondel of Fragility, Ming's Heart, Mageblood, Voices (4 Sinister Sockets) | - |
| `bloodmage_firestorm_uv` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Ingenuity, Prism of Belief (Firestorm), Voices (4 Sinister Sockets) | Wildsurge Incantation |
| `lich_hexblast_r3` | Dialla's Desire, Rakiata's Flow, Concentrated Area, Deliberation, Chaos Mastery | Trenchtimbre, Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `lich_hexblast` | Dialla's Desire, Rakiata's Flow, Concentrated Area, Deliberation, Chaos Mastery | Trenchtimbre, Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `smithofkitava_hammerofthegods_r3` | Zerphi's Infamy, Close Combat II, Concentrated Area, Deliberation, Inexorable Critical I | Crest of Ardura, Blood Price, Kalandra's Touch, Ming's Heart, Mageblood, Voices (4 Sinister Sockets) | Crimson Assault |
| `smithofkitava_hammerofthegods` | Zerphi's Infamy, Close Combat II, Concentrated Area, Deliberation, Inexorable Critical I | Crest of Ardura, Atsak's Sight, Ming's Heart, Mageblood, Voices (4 Sinister Sockets) | Crimson Assault |
| `stormweaver_comet_uv` | Deadly Poison II, Rakiata's Flow, Concentrated Area, Considered Casting, Elemental Focus | Atsak's Sight, Plaguefinger, Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Comet) | - |
| `warbringer_hammerofthegods` | Zerphi's Infamy, Uul-Netol's Embrace, Concentrated Area, Inexorable Critical I, Deliberation | Blood Price, Loreweave, Ming's Heart, Mageblood, Voices (4 Sinister Sockets) | - |
| `infernalist_emberfusillade_uv` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `deadeye_rainofarrows_uv` | Zerphi's Infamy, Rakiata's Flow, Concentrated Area, Hourglass, Elemental Armament II | Blood Price, Irongrasp, Wake of Destruction, Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Rain of Arrows) | - |
| `discipleofvarashta_firestorm` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Mageblood, Prism of Belief (Firestorm), Voices (4 Sinister Sockets) | Eldritch Battery, Wildsurge Incantation |
| `bloodmage_arc_uv` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Considered Casting | Trenchtimbre, Ingenuity, Voices (4 Sinister Sockets) | Eldritch Battery |
| `smithofkitava_superchargedslam` | Zerphi's Infamy, Close Combat II, Concentrated Area, Garukhan's Resolve, Uul-Netol's Embrace | Ming's Heart, Ingenuity, Voices (4 Sinister Sockets), Prism of Belief (Supercharged Slam) | - |
| `chronomancer_firestorm` | Rakiata's Flow, Elemental Focus, Considered Casting, Concentrated Area, Hourglass | Mageblood, Prism of Belief (Firestorm), Voices (4 Sinister Sockets) | Eldritch Battery, Wildsurge Incantation |
| `discipleofvarashta_comet` | Unleash, Rakiata's Flow, Concentrated Area, Considered Casting, Elemental Focus | Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Comet) | Eldritch Battery |
| `lich_skeletalsniper` | Pinpoint Critical, Poison III, Feeding Frenzy I, Uul-Netol's Embrace, Dialla's Desire | Bones of Ullr, Prism of Belief (Skeletal Sniper), Voices (4 Sinister Sockets) | - |
| `chronomancer_comet` | Unleash, Rakiata's Flow, Concentrated Area, Considered Casting, Elemental Focus | Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Comet) | Eldritch Battery |
| `chronomancer_emberfusillade` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices (4 Sinister Sockets) | Eldritch Battery |
| `infernalist_skeletalsniper` | Rakiata's Flow, Poison III, Feeding Frenzy I, Uul-Netol's Embrace, Dialla's Desire | Bones of Ullr, Prism of Belief (Skeletal Sniper), Voices (4 Sinister Sockets) | - |
| `discipleofvarashta_emberfusillade` | Living Lightning II, Minion Pact II, Rakiata's Flow, Elemental Focus, Deliberation | Mageblood, Voices (4 Sinister Sockets) | - |
| `tactician_plasmablast` | Rakiata's Flow, Garukhan's Resolve, Zerphi's Infamy, Elemental Armament II, Elemental Focus | Blood Price, Perfidy, Wake of Destruction, Ingenuity, Voices (4 Sinister Sockets), Prism of Belief (Plasma Blast) | - |
| `abyssallich_skeletalfrostmage` | Rakiata's Flow, Dialla's Desire, Feeding Frenzy I, Elemental Focus, Cold Attunement | Bones of Ullr, Voices (4 Sinister Sockets), Prism of Belief (Skeletal Frost Mage) | - |
| `acolyteofchayula_fallingthunder` | Rakiata's Flow, Zerphi's Infamy, Hit and Run, Embitter, Aftershock II | Collapsing Horizon, Wake of Destruction, Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Falling Thunder) | - |
| `acolyteofchayula_icestrike` | Rakiata's Flow, Zerphi's Infamy, Embitter, Hit and Run, Concentrated Area | Wake of Destruction, Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Ice Strike) | Chaos Inoculation |
| `tactician_armourpiercingrounds` | Rakiata's Flow, Fresh Clip II, Hit and Run, Elemental Focus, Elemental Armament II | Hyrri's Ire, Wake of Destruction, Mageblood, Voices (4 Sinister Sockets), Prism of Belief (Armour Piercing Rounds) | - |
| `discipleofvarashta_frostbolt` | Elemental Focus, Rakiata's Flow, Concentrated Area, Inexorable Critical I, Deliberation | Mageblood, Voices (4 Sinister Sockets) | - |

</details>

## Survivability runs

Eight runs with the survivability score (score = damage^(1−w) × effective HP^w) and approximations on
(1 kill per second), same realistic settings, uniques with all versions. Effective HP is PoB's
effective hit pool against its default enemy hits. They were run after the Runic Ward fix to the
effective HP calculation (commit 8efa6ca9d).

| Build | Survivability weight | Approx. | Combined DPS | Effective HP | Life / ES | Resistances |
|---|---:|:---:|---:|---:|---|---|
| Blood Mage Hexblast | 0% | on | 164.4M | 1,792 | 1,800 / 0 | −5% |
| Blood Mage Hexblast | 25% | on | 73.8M | 21,055 | 2,175 / 244 | capped |
| Blood Mage Hexblast | 50% | off | 18.8M | 144,398 | 3,484 / 1,183 | capped |
| Blood Mage Hexblast | 50% | on | 21.9M | 75,895 | 3,061 / 1,091 | capped |
| Titan Hammer of the Gods | 50% | on | 7.9M | 914,468 | 2,709 / 222 | capped |
| Lich Skeletal Sniper | 50% | on | 3.3M | 230,697 | 2,387 / 0 | capped |
| Infernalist Comet | 50% | on | 8.5M | 105,137 | 2,406 / 6,905 | 65% |
| Deadeye Rain of Arrows | 50% | on | 15.2M | 85,212 | 2,616 / 0 | capped |

- At 25% weight Hexblast keeps 45% of its damage and gets about 12 times the effective HP, with
  capped resistances. At 50% it trades most of its damage for defence.
- **Approximations** didn't change the damage-only build (164,404,159 both ways). With them on,
  every survivability build picked the "Legacy of Keeper of the Arc" rune, whose alternating
  "Take 20% less Damage from Hits" counts half as an approximation. The run with them off didn't.
- The two Hexblast runs at 50% differ mainly because the search took different paths. One run per
  setting can't settle which is better.
- Effective HP is a hit pool, so recovery (regeneration, leech, recovery on kill) doesn't count
  toward the score. Most builds end with no net life recovery.

## Tankiest builds

Ten class and skill combinations with survivability weight 1, so the score is effective HP only, with
approximations on and the same realistic settings. Damage doesn't count at all, so these builds deal
almost none. They show how much defence the engine can stack.

| # | Build | Effective HP | Life / ES | Armour / Evasion | Block | Max hit (phys / fire) | Net Life recovery |
|---:|---|---:|---|---|---:|---|---:|
| 1 | Titan Earthquake | endless | 4,166 / 0 | 50,020 / 32,802 | 50% | 9,199 / 26,926 | 41.7/s |
| 2 | Warbringer Shield Charge | endless | 2,668 / 188 | 35,817 / 28,463 | 60% | 8,018 / 20,902 | 13.3/s |
| 3 | Chronomancer Comet | endless | 2,537 / 89 | 34,757 / 21,725 | 58% | 7,667 / 13,220 | – |
| 4 | Lich Skeletal Sniper | 3,047,779 | 2,831 / 3,796 | 23,343 / 30,801 | 58% | 13,204 / 40,839 | 4.8/s |
| 5 | Pathfinder Rain of Arrows | 1,950,303 | 2,651 / 0 | 34,242 / 35,073 | 50% | 9,478 / 26,883 | – |
| 6 | Shaman Fury of the Mountain | 1,881,205 | 4,434 / 0 | 32,532 / 32,814 | 17% | 13,788 / 35,944 | – |
| 7 | Gemling Legionnaire Fragmentation Rounds | 1,853,618 | 4,596 / 0 | 31,862 / 33,042 | 16% | 12,323 / 33,399 | – |
| 8 | Amazon Lightning Spear | 1,703,648 | 3,104 / 284 | 41,170 / 51,299 | 50% | 9,191 / 26,210 | – |
| 9 | Witchhunter Galvanic Shards | 772,045 | 3,484 / 338 | 35,535 / 35,053 | 17% | 8,277 / 32,939 | – |
| 10 | Invoker Ice Strike | 562,890 | 3,321 / 531 | 27,294 / 30,737 | 15% | 9,049 / 31,548 | – |

- **"Endless"** means the build recovers more per enemy attack than it loses against PoB's default enemy,
  so the effective HP simulation never ends. The Chronomancer, for example, recovers 119 Life and
  12 ES per block, blocks 58% of hits and isn't hit at all 68% of the time. The optimizer caps
  endless at one value, so the order of the top three is arbitrary. By maximum hit taken, Titan leads.
- Every build caps or overcaps its resistances except the Chronomancer, which out-heals the default
  enemy anyway.
- The largest single hits are taken by the Lich (13.2k physical, 40.8k fire), thanks to its large
  Energy Shield.

## Damage builds with approximations

The ten best damage combinations, run again on the current engine with approximations on (1 kill per
second) and damage as the only score.

| # | Build | Rares only | With uniques |
|---:|---|---:|---:|
| 1 | Blood Mage Hexblast | 90.8M | 164.4M |
| 2 | Blood Mage Comet | 49.9M | 84.1M |
| 3 | Infernalist Comet | 39.6M | 74.2M |
| 4 | Blood Mage Ember Fusillade | 55.3M | 73.1M |
| 5 | Titan Hammer of the Gods | 36.5M | 67.2M |
| 6 | Blood Mage Firestorm | 36.1M | 58.5M |
| 7 | Lich Hexblast | 43.3M | 56.4M |
| 8 | Smith of Kitava Hammer of the Gods | 19.2M | 51.1M |
| 9 | Stormweaver Comet | 14.2M | 47.1M |
| 10 | Warbringer Hammer of the Gods | 21.0M | 47.1M |

Every result is identical to the earlier runs of the same build, to the last digit. The approximations
so far only cover defence and recovery, and the new defence mechanics don't change damage. Damage
approximations, such as Elemental Infusion and Archon uptime, are the next step of the
[calculation gaps plan](archive/calculationGapsPlan.md).

## Runs on the full engine

The ten best damage builds and four survivability builds, run again after Archon Buff effects,
Elemental Infusions, charges, ailments, Thorns and the second approximation pass were added
(commit d53814ae9). Approximations on (1 kill per second), same realistic settings.

| Build | Before (approximations, defence only) | Full engine |
|---|---:|---:|
| Blood Mage Hexblast | 164.4M | 164.4M |
| Blood Mage Comet | 84.1M | 78.0M |
| Blood Mage Ember Fusillade | 73.1M | 77.4M |
| Titan Hammer of the Gods | 67.2M | 68.3M |
| Infernalist Comet | 74.2M | 64.9M |
| Blood Mage Firestorm | 58.5M | 63.7M |
| Lich Hexblast | 56.4M | 58.4M |
| Smith of Kitava Hammer of the Gods | 51.1M | 51.1M |
| Warbringer Hammer of the Gods | 47.1M | 48.6M |
| Stormweaver Comet | 47.1M | 35.6M |

| Survivability 50% | Combined DPS | Effective HP |
|---|---:|---:|
| Titan Hammer of the Gods | 7.9M | 914,468 |
| Blood Mage Hexblast | 21.9M | 75,895 |
| Deadeye Rain of Arrows | 15.2M | 85,212 |
| Lich Skeletal Sniper | 3.2M | 235,837 |

- **Gains** come from Archon Buffs (25% more spell damage of the element, with an estimated uptime)
  and the other new mechanics: Ember Fusillade, Firestorm, Lich Hexblast, Titan and Warbringer.
- **The drops are search variance, not lost damage.** The earlier Comet and Stormweaver builds still
  calculate to 84.1M, 74.2M and 47.6M on the full engine; the optimizer simply didn't find them again.
  With more options, its greedy search can end in a weaker local optimum. See the optimizer item in
  the [calculation gaps plan](archive/calculationGapsPlan.md).

## Skills from items and the tree

Skills that no gem gives but a unique item or a passive node does (91 uniques, 45 nodes in the data), built with `--skill` and, where a name is
also a gem, `--skill-source item|tree`. Level 95 (not 92), `--roll 0.6`, `--item-level 75`, `--assume sustained`, approximations on (1 kill per
second). The optimiser equips the unique (or allocates the node) and keeps it for the whole search.

1. **Baseline**: all 101 skills that are not also gems, 8 classes, level 95, no search: 39 deal damage with a bare character.
2. **Screen** (66 runs, `--rounds 1 --tree-width 1 --no-combos`, tree skills rares only): 47 scored, 19 stopped with "The skill deals no damage in
   this setup" (auras, buffs, utility, and the skills the [calculation gaps plan](archive/calculationGapsPlan.md) lists under *Skills from items and the tree
   without damage*). Item skills ran on one class chosen by skill type where the baseline didn't name one.
3. **Full runs** (24 runs): the best eight of the screen, default search, `--unique-variants`, three runs each. All three runs of every skill scored
   exactly the same.

| # | Skill | Source | Class / ascendancy | Rares only | With uniques |
|---:|---|---|---|---:|---:|
| 1 | Supporting Fire | node | Mercenary / Tactician | 7.25M | 9.93M |
| 2 | Kelari's Malediction | node | Sorceress / Disciple of Varashta | 3.29M | 8.15M |
| 3 | Wild Protector | node | Huntress / Spirit Walker | 6.61M | 8.10M |
| 4 | Compose Requiem | Last Lament | Mercenary | - | 7.64M |
| 5 | Shattering Concoction | node | Ranger / Pathfinder | 4.05M | 6.74M |
| 6 | Fulminating Concoction | node | Ranger / Pathfinder | 4.44M | 6.62M |
| 7 | Explosive Concoction | node | Ranger / Pathfinder | 3.21M | 5.25M |
| 8 | Icestorm | The Whispering Ice | Witch | - | 4.47M |

Screen scores of the others that scored (rares only for nodes, with uniques for items): Lightning Bolt 1.60M, Vivid Stampede 1.34M, Decompose 1.23M,
Firebolt 0.99M, Molten Crash 0.95M, Elemental Surge 0.93M, Ruzhan, the Blazing Sword 0.91M, Molten Shower 0.89M, Summon Infernal Hound 0.87M, Azmerian
Wolf 0.82M, Bleeding Concoction 0.77M, Crushing Fear 0.74M, and 23 below that.

None of them comes near the gem builds above (Blood Mage Hexblast 164M with uniques): the best skill from an item or a node is Supporting Fire at
9.9M. The skills with a trigger the engine can't count yet (Elemental Storm, Valako's Charge, the meta skills, ...) are not in these numbers.

## Skills from the never-tried screen

The 157 skills no earlier run had tried were screened (level 95, one class each, rares only): 123 scored, 34 failed with "the skill deals no damage in
this setup" (except the three grenades, which hit the watchdog). The best-scoring skills were Meta skills - Pounce 42.2M, Lightning Warp 35.1M,
Blasphemy 30.0M, Spell Totem 27.7M, Animus Splinters 23.4M, Mortar Cannon 22.1M, the Invocations and others - built around the same Detonate Dead, Hexblast
and Profane Ritual Spells and saying nothing about the skill; Lightning Warp in particular is suspect (see the [calculation gaps plan](archive/calculationGapsPlan.md)).
None of them is built at full depth. The 10 genuine non-meta skills that scored are built below.

Screen numbers (rares only, one round, kept separate from the full runs): Skyfall 21.08M, Snap 20.96M, Oil Barrage 16.30M, Bone Cage 16.29M, Flame
Breath 13.03M, Flicker Strike 11.81M, Rapid Shot 11.40M, Coiling Bolts 10.44M, Walking Calamity 10.20M, Devour 8.93M.

Level 95 (not 92), `--roll 0.6`, `--item-level 75`, `--assume sustained`, `--approx`, `--per-second`, `--unique-variants`, default search, three runs each. All
three runs of every skill scored exactly the same.

| # | Skill | Class / ascendancy | Rares only | With uniques |
|---:|---|---:|---:|---:|
| 1 | Skyfall | Witch / Infernalist | 61.74M | 81.23M |
| 2 | Bone Cage | Witch / Blood Mage | 30.69M | 55.68M |
| 3 | Snap | Sorceress / Chronomancer | 21.86M | 25.81M |
| 4 | Rapid Shot | Mercenary / Gemling Legionnaire | 20.49M | 33.81M |
| 5 | Oil Barrage | Druid / Oracle | 20.33M | 32.59M |
| 6 | Coiling Bolts | Witch / Blood Mage | 20.30M | 42.03M |
| 7 | Flicker Strike | Monk / Invoker | 18.18M | 33.43M |
| 8 | Flame Breath | Druid / Oracle | 16.99M | 32.24M |
| 9 | Devour | Druid / Shaman | 13.93M | 22.75M |
| 10 | Walking Calamity | Druid / Oracle | 12.04M | 22.48M |

By with-uniques score the order is 1 Skyfall 81.2M, 2 Bone Cage 55.7M, 3 Coiling Bolts 42.0M, 4 Rapid Shot 33.8M, 5 Flicker Strike 33.4M, 6 Oil Barrage
32.6M, 7 Flame Breath 32.2M, 8 Snap 25.8M, 9 Devour 22.8M, 10 Walking Calamity 22.5M. Snap is where uniques add least (+3.9M); Skyfall, which the screen
gave 21.1M, jumps most with the full search, to 61.7M rares-only and 81.2M with uniques. Even the best of the ten stays well short of the gem builds
above (Blood Mage Hexblast 164M with uniques). The 34-failed-skills cause is in the [calculation gaps plan](archive/calculationGapsPlan.md).

### Never-tried missing-combo batch (November 2026)

A second pass over the never-tried combos - one bare class and one skill each, 96 variants, level 95, `--roll 0.6`, `--item-level 75`,
`--assume sustained`, `--approx`, `--unique-variants`, `--per-second`. Three at a time, started November 25, 11:08 (pid 1920); the batch file
(`untried_unrun_full.batch`, in the AIProgressFolder investigation folder) has the full list. **The user stopped the run on November 25
at ~20:56, before it finished.** Final state: **93 of 96 variants complete (rares + uniques)**; 3 unrecoverable. The batch process is no
longer running and no `batch-results.txt` exists.

- 90 variants completed and logged (`Build with uniques` in the variant log, plus `.txt`/`.xml`/`.code.txt` artifacts on disk).
- 3 more (Toxic Domain, Herald of Ice, Herald of Thunder) have complete artifacts - `(uniques).txt`/`.xml`/`.code.txt` from the 18:27-18:29
  run and `(rares).txt`/`.xml` refreshed by a mid-run re-run at 20:49-20:56 - but their `.log` shows that re-run was interrupted at the
  rares stage (round 2 jewels), so their `.log` no longer shows `Build with uniques`. The completed `.txt` artifacts remain valid and
  are quoted below (Combined DPS 105,561 / 88,900 / 88,900).
- 3 variants unrecoverable: Ice Tipped Arrows Ranger (`'Ice Tipped Arrows' is not an active skill gem, and no unique or passive node
  grants it`), Flash Grenade Mercenary (optimizer watchdog kill: 474 MB Lua memory, 900 s since progress, at round 2 passive tree) and Oil
  Grenade Mercenary (watchdog kill: 232 MB, 900 s since progress, at round 2 passive tree). These three are permanent, not "pending".
  (Update, December 2026: the tree-loop fix in ac2529cf5 resolved the grenade watchdog kills - Cluster Grenade 1.38M, Explosive Grenade 5.11M,
  Voltaic Grenade 2.33M - and the coverage report now logs progress, so the Flash and Oil Grenade Mercenary runs complete the full pipeline.)

Failures mid-run: six variants crashed at 16:10 with `OptimizeBuild.lua:203: attempt to call global 'newBuild' (a nil value)` - Magnetic Salvo
Ranger, Stormblast Bolts Mercenary, Toxic Growth Ranger, Spearfield Huntress, Rhoa Mount Witch and Cackling Companies Witch. All six were
re-run and completed (ranks 63/66/68/69/75/83 below).

| Skill | Class / ascendancy | Rares only | With uniques |
|---:|---|---:|---:|
| Detonate Dead | Sorceress / Stormweaver | 21.34M | **30.54M** |
| Thrashing Vines | Witch / Blood Mage | 15.38M | **29.98M** |
| Entangle | Witch / Blood Mage | 13.11M | **28.81M** |
| Unearth | Witch / Blood Mage | 12.93M | **27.75M** |
| Leap Slam | Warrior / Titan | 10.17M | **25.84M** |
| Bitter Dead | Sorceress / Stormweaver | 11.60M | **18.85M** |
| Rend | Druid / Oracle | 6.84M | **16.55M** |
| Rampage | Druid / Oracle | 6.50M | **16.45M** |
| Skeletal Storm Mage | Witch / Blood Mage | 9.43M | **16.42M** |
| Stampede | Warrior / Titan | 7.43M | **16.42M** |
| Skeletal Brute | Witch / Infernalist | 9.58M | **16.29M** |
| Perfect Strike | Warrior / Smith of Kitava | 7.28M | **16.13M** |
| Blood Hunt | Huntress / Amazon | 6.46M | **14.47M** |
| Frostflame Nova | Sorceress / Stormweaver | 10.81M | **14.24M** |
| Orb of Storms | Sorceress / Stormweaver | 6.97M | **14.07M** |
| Wind Serpent's Fury | Huntress / Amazon | 6.05M | **13.49M** |
| Furious Slam | Druid / Shaman | 7.14M | **13.40M** |
| Incinerate | Sorceress / Stormweaver | 5.85M | **12.26M** |
| Skeletal Arsonist | Witch / Lich | 6.78M | **12.09M** |
| Glacial Lance | Huntress / Amazon | 5.96M | **12.06M** |
| Skeletal Reaver | Witch / Lich | 7.56M | **11.73M** |
| Shattering Palm | Monk / Invoker | 7.56M | **11.31M** |
| Escape Shot | Ranger / Deadeye | 5.37M | **11.30M** |
| Cull The Weak | Huntress / Amazon | 4.70M | **11.26M** |
| Staggering Palm | Monk / Invoker | 6.76M | **11.24M** |
| Rolling Magma | Druid / Oracle | 6.47M | **10.84M** |
| Armour Breaker | Warrior / Smith of Kitava | 3.80M | **10.27M** |
| Poisonburst Arrow | Ranger / Deadeye | 5.34M | **9.96M** |
| Siphoning Strike | Monk / Invoker | 6.44M | **9.88M** |
| Cross Slash | Druid / Oracle | 4.84M | **9.62M** |
| Thunderous Leap | Huntress / Amazon | 3.67M | **9.22M** |
| Molten Blast | Warrior / Smith of Kitava | 5.39M | **9.15M** |
| Flame Wall | Sorceress / Stormweaver | 5.59M | **9.14M** |
| Vaulting Impact | Monk / Invoker | 4.28M | **9.07M** |
| Wind Blast | Monk / Invoker | 4.95M | **8.92M** |
| Shockburst Rounds | Mercenary / Gemling Legionnaire | 5.19M | **8.79M** |
| Detonating Arrow | Ranger / Deadeye | 5.60M | **8.78M** |
| Electrocuting Arrow | Ranger / Deadeye | 5.48M | **8.51M** |
| Primal Strikes | Huntress / Amazon | 3.94M | **8.37M** |
| Vine Arrow | Ranger / Deadeye | 4.31M | **8.19M** |
| Whirling Slash | Huntress / Amazon | 4.01M | **8.19M** |
| Lunar Assault | Druid / Oracle | 4.53M | **7.26M** |
| Flameblast | Sorceress / Chronomancer | 4.02M | **7.07M** |
| Solar Orb | Sorceress / Stormweaver | 3.72M | **7.03M** |
| Wave of Frost | Monk / Invoker | 4.33M | **6.93M** |
| Frost Bomb | Sorceress / Stormweaver | 4.33M | **6.69M** |
| Freezing Salvo | Ranger / Deadeye | 4.22M | **6.63M** |
| Snipe | Ranger / Deadeye | 3.07M | **6.58M** |
| Gathering Storm | Monk / Invoker | 3.08M | **6.24M** |
| Disengage | Huntress / Amazon | 2.80M | **5.93M** |
| Fragments Of The Past | Ranger / Pathfinder | 2.70M | **5.83M** |
| Rain of Blades | Warrior / Smith of Kitava | 2.71M | **5.70M** |
| Shield Wall | Warrior / Smith of Kitava | 1.56M | **5.63M** |
| Lightning Rod | Ranger / Deadeye | 3.42M | **5.47M** |
| Rake | Huntress / Amazon | 2.22M | **5.10M** |
| Frost Wall | Sorceress / Chronomancer | 2.52M | **4.98M** |
| Gas Arrow | Ranger / Deadeye | 2.77M | **4.83M** |
| Ice Shards | Mercenary / Gemling Legionnaire | 2.80M | **4.66M** |
| Whirling Assault | Monk / Invoker | 2.04M | **4.35M** |
| Glacial Cascade | Monk / Invoker | 2.74M | **4.06M** |
| Wardbound Minions | Witch / Lich | 2.57M | **3.92M** |
| Glacial Bolt | Mercenary / Gemling Legionnaire | 2.27M | **3.69M** |
| Spearfield | Huntress / Amazon | 1.51M | **3.68M** |
| Frost Darts | Sorceress / Stormweaver | 2.31M | **3.10M** |
| Gas Grenade | Mercenary / Gemling Legionnaire | 1.88M | **2.85M** |
| Toxic Growth | Ranger / Deadeye | 1.27M | **2.70M** |
| Siege Cascade | Mercenary / Gemling Legionnaire | 1.51M | **2.57M** |
| Stormblast Bolts | Mercenary / Gemling Legionnaire | 1.52M | **2.49M** |
| Magnetic Salvo | Ranger / Deadeye | 1.56M | **2.41M** |
| Resonating Shield | Warrior / Smith of Kitava | 666,741 | **2.36M** |
| Detonate Living | Witch / Blood Mage | 1.09M | **2.33M** |
| Charged Staff | Monk / Invoker | 1.38M | **1.98M** |
| Rapid Assault | Huntress / Amazon | 744,438 | **1.97M** |
| Profane Ritual | Witch / Blood Mage | 1.42M | **1.84M** |
| Cackling Companions | Witch / Blood Mage | 1.14M | **1.67M** |
| Voltaic Barrier | Warrior / Smith of Kitava | 795,287 | **1.59M** |
| Ravenous Swarm | Witch / Blood Mage | 1.06M | **1.32M** |
| Conductive Runes | Warrior / Smith of Kitava | 687,791 | **1.19M** |
| Wolf Pack | Witch / Blood Mage | 671,503 | **1.01M** |
| Incendiary Shot | Mercenary / Gemling Legionnaire | 660,749 | **989,869** |
| Eye of Winter | Sorceress / Chronomancer | 259,552 | **910,663** |
| Shockwave Totem | Warrior / Smith of Kitava | 420,844 | **903,216** |
| Rhoa Mount | Witch / Blood Mage | 699,723 | **901,421** |
| Raise Zombie | Witch / Blood Mage | 397,153 | **535,377** |
| Detonate Minion | Warrior / Smith of Kitava | 125,937 | **265,971** |
| Frozen Locus | Monk / Invoker | 106,527 | **177,083** |
| Contagion | Witch / Blood Mage | 135,652 | **168,729** |
| Arctic Howl | Druid / Oracle | 43,098 | **153,352** |
| Herald of Blood | Warrior / Smith of Kitava | 58,177 | **146,039** |
| Toxic Domain | Ranger / Deadeye | 36,225 | **105,561** |
| Herald of Ice | Warrior / Smith of Kitava | 18,772 | **88,900** |
| Herald of Thunder | Warrior / Smith of Kitava | 18,772 | **88,900** |
| Seismic Cry | Witch / Blood Mage | 36,633 | **88,886** |

These are the optimizer's own scores (the `Rare-only build` / `Build with uniques` lines in the variant logs, i.e. the `--per-second` ranking
basis the batch uses). For Rampage, Bitter Dead, Frostflame Nova, Staggering Palm and Shattering Palm the skill reports average damage rather
than DPS, and the score the batch ranks is that value at the skill's rate: the `.txt`'s displayed "Combined DPS" is the per-use average, not
the per-second score. Skeletal Storm Mage, Skeletal Brute, Skeletal Arsonist, Skeletal Reaver and Unearth total their own Combined DPS plus
their minions (the `.txt` shows the per-minion hit DPS); their totals include the minion count (28 minions for Storm Mage, 25 rares / 31
uniques for Arsonist, 34 rares / 45 uniques for Reaver, 1 gem for Unearth). The three file-only variants (Toxic Domain, Herald of Ice, Herald
of Thunder) report the `.txt`'s displayed Combined DPS from the original (18:27-18:29) run.

- Top 10 with uniques: Detonate Dead 30.54M, Thrashing Vines 29.98M, Entangle 28.81M, Unearth 27.75M, Leap Slam 25.84M, Bitter Dead 18.85M, Rend 16.55M, Rampage 16.45M, Skeletal Storm Mage 16.42M, Stampede 16.42M.
- The bottom of the list (ranks 85-93) drops to 266k-89k - Detonate Minion 265,971, Frozen Locus 177,083, Contagion 168,729, Arctic Howl 153,352, Herald of Blood 146,039, Toxic Domain 105,561, Herald of Ice/Thunder 88,900 each, Seismic Cry 88,886.
- The 93 completed combos stay in the same low-tens-of-millions band as the rest of the non-meta skills (Skyfall 81.2M with uniques remains the best of the group) - the gem builds above (Blood Mage Hexblast 164M with uniques) stay the outlier. Against the poe.ninja reference profile this investigation looked at (level 100, hand-crafted gear): Detonate Dead 9.6M on the page vs 30.54M here, Entangle 162k on the page vs 28.81M here - different calculators, levels and gear, not like-for-like, and the numbers in either direction remain the honest ones to quote.

**Live poe.ninja capture (Nov 25, 13:35) - a DIFFERENT profile, not the recorded reference.**
Starting from the user-opened live page (dekkakza#4456, character ตอกตูด, FORBIDDEN RITES), saved to PDF
from the real Firefox window (`Path of Exile2-poe.ninja.pdf`, 7 pages). Level 100 Shaman, Skyfall flagship
(0.7/s, 100% / 2695% crit, 2.1m radius, 21.4s duration, AVG 1.2B; Lightning 38M / Cold 4.0M / Physical 1.1M /
Fire 233k, Gem 40, 0.67/s, 21.42s), plus Comet 553M, Snap AVG 410M, Lightning Warp AVG 183M, Arc 130M,
Fireball 111M, Spark 77M, Frost Bomb AVG 57M, Maul 2.9k, Cackling Companions 0.2k — ≈2.72B listed.
Keystones Eldritch Battery, Mind Over Matter, Pain Attunement; Ascendancies Sacred Flow, Turning of the
Seasons, Wisdom of the Maji; all main-skill gems ~level 40 with Minion Pact II; Life 2,365, mana 19,023,
Spirit 256, max hit 22k/19k/19k/19k/29k, mana regen 789/s. This is not the recorded reference profile
(NikaTheHighGod / TheBeaterZz#4427 / Dark Consequences, 2.1B): different builder, different character,
different build, different league lineage. It shows the same ≥2.5B band with a Skyfall kit instead of
Dark Consequences - the band is broad, not Dark-Consequences-specific. Full parse in
`AIProgressFolder/PathOfBuilding-PoE2/poe_ninja_investigate/pickup-notes.md`.

**Import code pasted from that page and loaded headless (Nov 25, 13:47).**
The user pasted the page's poe.ninja import code directly. Decoded with urllib/base64/zlib (not the Lua
stub, whose Deflate/Inflate are unimplemented) to a 69.6 KB `build.xml` - same account and character as
the live capture above: Level 100, `className="Druid"` / `ascendClassName="Shaman"`, 121 / 102 / 786,
Life 2,365, Spirit 256, resistances -15/-15/-15/+22%, keystones Eldritch Battery, Mind Over Matter,
Pain Attunement, ascendancies Sacred Flow / Turning of the Seasons / Wisdom of the Maji, 22 skills,
`targetVersion="0_1"`, `mainSocketGroup="14"`. Loaded into the repo headless (`loadBuildFromXML` + the
repo's own `optimizer.Describe`): Combined DPS 153,158,304 for the main group, **hit DPS 722,907,193**
(78.0% crit, 2695% crit multiplier, 4.72/s), Life 2,365, survivability 18,825 EHP, max hit
20,386 / 17,727 / 17,727 / 17,727 / 26,135, recovery 266.4/s, spirit -54 of 256 unreserved,
UNMET Dex requirement 102/157. The XML's own stored site stats (not the repo's recomputation):
183,413,164 AverageHit / 865,710,135 TotalDPS / 82.94% crit / 4.72/s / 2.1m - about 19% higher than the
repo's recomputation of the same group. The page's headline (Skyfall AVG 1.2B, ~2.72B across the listed
main skills) is a different skill than the repo's main group: the repo treats group 14 - Cast on
Elemental Ailment, Snap + Lightning Warp - as the main skill, while the page showcases Skyfall (group 15).
The full report is in `AIProgressFolder/PathOfBuilding-PoE2/poe_ninja_investigate/report.txt`.
All of the page's prints must be read as poe.ninja's own values (different engine version, different
tree data, gem-level display convention); nothing about this is a like-for-like like-for-like check.

## Unrun skills batch (December 2026)

The 108 skill gems no earlier run or screen had mentioned (`grep -F` of all 263 granted-effect names against this file) were
screened by hand-picked class pairings - the damage-capable ones only. Settings: level 95, `--roll 0.6`, `--item-level 75`,
`--rounds 1 --no-uniques --tree-width 1 --assume sustained --jobs 1`, three optimisers at a time, in the sandbox (LuaJIT, not
the bundled Windows runtime). Artifacts: `AIProgressFolder/PathOfBuilding-PoE2/d13_maxdps/` (screen `.xml`/`.txt` per combo,
`full/` for the full runs, `logs/`, `batch.log`).

Screen scores (rares only, one round - kept separate from the full runs):

| Skill | Class (screen) | Screen score |
|---|---|---:|
| Hand of Chayula | Witch | 32.17M |
| Dark Effigy | Witch | 17.37M |
| Skeletal Frost Mage | Witch | 8.07M |
| Skeletal Reaver | Witch | 4.47M |
| Skeletal Arsonist | Witch | 3.80M |
| Ice-Tipped Arrows | Ranger | 3.42M |
| Cull the Weak | Huntress | 2.73M |
| Grim Pillars | Sorceress | 1.86M |
| Fragments of the Past | Sorceress | 0.94M |
| Artillery Ballista | Witch | 0.14M |
| Detonate Minion | Witch | 0.08M |

Notes: the minion gems are named without the "Minion" suffix (`--skill "Skeletal Arsonist"`, not the granted-effect name);
`Ice-Tipped Arrows` with the hyphen is a valid gem name - the November batch's permanent failure was the unhyphenated spelling.
The screen failed with "deals no damage" for Elemental Sundering, Mantra of Destruction (a Combo finisher the screen cannot
charge), Triskelion Cascade and Sniper's Mark - all four are empower/support skills, not damage skills of their own; Explosive
Demise is the gem `Detonate Minion`.

Full runs (default search, with uniques, `--approx --per-second --unique-variants --jobs 3`, level 95) of the top scorers:

| Skill | Class / ascendancy | Rares only | With uniques |
|---|---|---:|---:|
| Hand of Chayula | Witch / Blood Mage | 85.49M | 193.15M |
| Dark Effigy | Witch / Blood Mage | 28.71M | 37.09M |
| Skeletal Frost Mage | Witch / Blood Mage (auto pick) | 10.47M | 17.32M |

The Hand of Chayula run is the highest score any run in this document has produced - 193.15M with uniques, above even the
Blood Mage Hexblast 164.4M record - but read it in context: it is a level-95 run (the batches above were level 92), a single
run (the November batch ran three per skill), and the score is the group's full DPS: the dash attack itself is 38.1M
Combined; the rest is the Detonate Dead and Hexblast it triggers through its socketed spells, plus Vulnerability, Voltaic
Mark and the weapon-set-2 offerings - the same meta family the never-tried screen warned about ("built around Detonate
Dead, Hexblast ... saying nothing about the skill"). Its gear (Mageblood, Prism of Belief, Rakiata's Flow, Doedre's
Undoing) and keystones are in `AIProgressFolder/PathOfBuilding-PoE2/d13_maxdps/full/Hand of Chayula Witch (uniques).txt`.
As a single-skill number the honest reading is: Hand of Chayula as a trigger vehicle is the strongest build found so far;
Hexblast remains the best single-gem build.

## Ground surfaces - shocked and ignited close-out (November 2026)

The proxy run that this pass was built on - `OptimizeBuild.py
--selftest` and the `--gaps` census - now reads the Ground surfaces family correctly:

- The **Drop Shocked Ground** boots unique (`UniqueShockedGroundWhileMoving1`) was a data + cache
  bug pair, not a parser bug. Two parts of the fix: statOrder re-tag `{ 3981 }` (the wrong stat
  `[3981]` - the crossbow wound-added-fire description) to `{ 4005 }`
  (`unique_boots_secondary_ground_shock_while_moving`, `stat_descriptions.lua` [4005]) in
  `src/Data/ModItemExclusive.lua`; and ModCache's stale literal `{nil, line}` (kept by the
  cache dispatcher) replaced with the fresh parse shape (`ShockBase BASE 20` with the
  `ActorCondition enemy OnShockedGround` tag). The anchored parser pattern was already in place in
  `specialModList` (`"drop shocked ground while moving, lasting (%d+) seconds"`) and is now served
  for real.
- The **Drop Ignited Ground** boots unique (`UniqueBurningGroundWhileMovingMaximumLife1`) was a
  statOrder mis-tag `{ 3980 }` (crossbow wound-added-fire) → `{ 4004 }` (the ignited text,
  `unique_boots_secondary_ground_ignite_while_moving_base_fire_damage_%_of_life`,
  `stat_descriptions.lua` [4004]); its fresh literal is unchanged in shape (`GroundIgniteBaseDamage`
  MAX 1 with `PercentStat` Life). Note the internal name says "BurningGround" - the data line is
  IGNITED Ground (the name/text mismatch is a known quirk, not a second mechanic; no standalone
  "Drop Burning Ground" line exists in the data).
- The **Creates Ignited Ground** charm unique (`UniqueCharmIgniteEnemiesInPresence1`) was a
  statOrder mis-tag `{ 5616 }` (the chaos-damage-resisted-by-lowest-resistance text) → `{ 5640 }`
  (`charm_ignite_ground_as_though_dealing_fire_damage_equal_to_x%_of_your_maximum_life_when_used`,
  `stat_descriptions.lua` [5640]), plus an anchored `specialModList` pattern mirroring the boots
  unique at `ModParser.lua` (same `GroundIgniteBaseDamage` MAX 1 + `PercentStat`-Life shape);
  ModCache literal updated to the fresh parse (`PercentStat` Life 500%).
- `-20% increased Spirit Reservation Efficiency` (the charm/spirit form) had the same dual closed
  pair earlier: parser pattern for the negative form + the cached literal fixed from
  `BASE -20` to `INC -20` (the fresh parse shape; verified).

Verification: fresh headless probes through `modLib.parseMod` (both through the cache dispatcher
and, for the two boots lines, via a fresh parse) confirm `ShockBase BASE 20` (tag
`OnShockedGround`, list = 1, extra = nil) for the shocked line; `GroundIgniteBaseDamage MAX 1`
+ `PercentStat` Life 500% for the charm line; `GroundIgniteBaseDamage MAX 1` + `PercentStat` Life
10% for the boots ignited line; all with nil extra. The census `--gaps` table drops the shocked-ground
and charm lines (891 rows / 725 unique lines, down from 892 / 726); the shocked-ground unique is gone
from `gaps.tsv`, the charm line is gone from the Ailments group (58 → 57). Neither the shocked nor
the charm line occurs in the recorded reference import build, so a reference re-run would not
display them; no reference re-run was made.

Regenerate discipline note: the ModCache file was edited in place (fresh parse output, literal —
byte-for-byte). An earlier `REGENERATE_MOD_CACHE=1` pass over the repo had silently dropped 10
hand-written stale literals that no live data line produces (the 8 stale nil-extra combined lines
- `-20% increased Spirit Reservation Efficiency 40% increased Reservation Efficiency of Minion Skills`,
  five `50% of your Base Life Regeneration...` variants, the two `Increases Movement Speed...`
  other-modifiers-except-sprinting variants, the `Your speed is Unaffected by Slows...` dodge-roll
  variant - plus two standalone `Grants Skill: Elemental Expression` / `Grants Skill: Elemental Storm`
  lines, which the tree nodes reference); the regeneration was reverted to HEAD and the 21 session
  literal updates re-applied key-matched (the stale lines kept verbatim). The current ModCache is
  HEAD + the 21 fresh literals, verified by a full probe sweep (shocked/ignited/sprinting/evasion/
  negative-spirit/Grants-Skill standalone lines all parse to the intended shapes).

## Post-Phase-3 re-baseline (2026-12-14)

After the CalcOffence fix plan's Phase 2 (B1–B7, upstream port) and Phase 3 (F3–F5), the reference
sweep was re-run (`calc_offence_fix/reference_sweep_u3/`, level 92, roll 0.6, sustained, restarts 1)
and every Phase-0 winner build was re-scored under the new code by loading its saved XML. Full
analysis and bisect evidence: `docs/phase-decisions.md` D-039.

Sweep winners (Combined DPS, rares / uniques):

| Build | Phase 0 | After fixes | Note |
|---|---|---|---|
| Hexblast Blood Mage | 30,010,131 / 75,053,834 | 31,456,167 / 44,798,779 | uniques Δ is search divergence; the old build still scores 75,053,834 |
| Viper Strike Shadow | 15,722,861 / 23,142,734 | 10,544,572 / 25,737,584 | F3+B5b; rares UNMET (known caveat); uniques Δ is a new, legitimately strong build |
| Rolling Slam | 11,762,017 / 41,345,285 | 997,468 / 6,550,072 | F3 bleed per-use term |

Per-build rescoring shows no calculation regression: the shifts decompose exactly into B5b
(crit-only ailment magnitude no longer applies to non-crit applications, VS poison −24%) and F3
(the showAverage CombinedDPS ailment term is now the per-use damage, DPS/Speed, instead of every
active stack's DPS × duration). The F3 invariant PerUseDamage == ailmentDPS / Speed holds on all
three reference builds (ratio 1.0000). Sweep winners alone conflate calc changes with greedy-search
sensitivity (restarts 1): with mid-search scores changed, the search can land on a different — and
for Hexblast uniques, worse — branch even though the old build's score is unchanged. Re-baseline
comparisons should therefore rescore the saved builds, not only compare sweep winners.

## Caveats

- Scores are what Path of Building calculates. Some modifiers on the chosen runes and uniques are marked
  "Not supported in PoB yet" and are left out, and some strong uniques (Trusted Kinship, Demon Stitcher,
  Scold's Bridle and others) could only be judged by their readable part. Every build's summary lists them under
  *Strong options the engine could not fully evaluate*.
- The optimizer maximises damage only. Defences, mana sustain and how the build plays are not part of the score.
- A score depends on the game data of the program version the runs were made with; later data changes can move
  the ranking.
