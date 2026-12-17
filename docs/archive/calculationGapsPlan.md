# Plan: closing the calculation gaps in PoB2

> **2026-12-17:** the forward-looking plan is
> [Re-measure and forward plan, 1.0 era](#re-measure-and-forward-plan-10-era-2026-12-17) below. It
> covers the 1.0 tree, the upstream 1.0 data export, items, gems, tree mechanics and dead mods.
> [phase2-phase3-plan.md](phase2-phase3-plan.md) (2026-12-08) and the "Remaining tasks" sections of
> this document are the historical record.

Path of Building for PoE2 cannot yet calculate a large share of the game's modifiers. A modifier the
engine can't read is worth nothing to the calculation, and so also to the [build optimizer](../buildOptimizer.md),
however strong it is in the game. This plan measures the gaps, sorts them by what it takes to close
them, and sets out the work in phases: real calculations first, an approximation model only for
what can't be calculated exactly.

**Decisions (November 2026)**
- Approximations are **off by default**. A button in the build screen's sidebar, next to *Optimizer* (*Approx: Off / On*),
  turns them on and off, along with the *Use approximations* option in the Configuration tab.
- **Defence mechanics come first**, alongside the parser work: Guard, recoup, stun, block, damage
  taken and recovery.

**Standing goal (directive, 2026-12-07)** — the optimizer work serves three named targets, and each
window's findings should move at least one of them forward:
1. **Highest-DPS build** — the top Combined DPS the engine can calculate.
2. **Overall best build** — the highest score with survivability weighed in (the balanced endgame of
   the `metric^(1−w) × EHP^w` score), not the damage-only winner.
3. **Tankiest build** — the highest survivable build (effective HP / max hit taken), which today
   trades its damage away entirely.

First results exist for all three in [buildOptimizerRuns.md](../buildOptimizerRuns.md) (Best builds
overall: Blood Mage Hexblast; Tankiest builds: Titan Earthquake at survivability weight 1), but the
goal is standing, not finished: the tankiest list is damage-free by construction, "overall best"
has no canonical weight yet, and EHP is a hit pool, so recovery only counts through the `--recovery`
term — closing the recovery, Guard and defence gaps above is what raises these targets.

*Update (December 2026, unrun-skills batch):* the highest-DPS target moved — Hand of Chayula / Witch / Blood Mage
scored 193.15M with uniques at level 95 (above Hexblast's 164.4M), documented in
[buildOptimizerRuns.md](../buildOptimizerRuns.md#unrun-skills-batch-december-2026).

## Re-measure and forward plan, 1.0 era (2026-12-17)

**This section is the forward plan.** It supersedes the "Remaining tasks" sections below and the
"no clean wiring left" conclusion of [phase2-phase3-plan.md](phase2-phase3-plan.md), which was true
for the pre-1.0 data and is not true any more. The two things that changed are the 1.0 passive tree
(merged here from upstream `2c47c3403`) and the 1.0 data export in `upstream/dev` (`d6633d642`),
which this branch doesn't have yet.

### What the census says now

The table counts entries with at least one line the engine can't read. "Fork" is `build-optimizer`
at `5728abfa8`. "Upstream" is `upstream/dev` at `3d6df1a66` (release 0.26.0, 127 commits ahead of
the merge base `97b8e1d34`). Both "now" columns come from one portable copy of `CalcGaps.lua` (no
optimizer dependency, so it also runs on upstream). The November column is from the optimizer's
`CoverageReport`, which groups tree nodes a little differently.

| Data | Nov 2026 | Fork now | Upstream now (1.0 data) |
|---|---:|---:|---:|
| Keystones | 10 of 33 | 12 of 38 | 15 of 38 |
| Ascendancy passives | 74 of 404 | 105 of 506 | 108 of 506 |
| Notables | 207 of 984 | 296 of 1,066 | 311 of 1,066 |
| Small passives | 186 of 3,074 | 276 of 3,812 | 279 of 3,812 |
| Unique items | 210 of 443 | 166 of 443 | 206 of 443 |
| Item affixes | 118 of 2,550 | 63 of 2,550 | 143 of 2,672 |
| Jewel affixes | 14 of 377 | 10 of 377 | 25 of 398 |
| Flask affixes | 24 of 78 | 24 of 78 | 24 of 78 |
| Charm affixes | 25 of 51 | 19 of 51 | 19 of 51 |
| Desecrated affixes | 55 of 388 | 22 of 388 | 85 of 443 |
| Corruption modifiers | 5 of 127 | 3 of 127 | 4 of 127 |
| Rune / soul core effects | 128 of 627 | 79 of 627 | 154 of 686 |
| Unreadable lines in total | 892 | 1,343 | 1,744 |
| Skill gems with an unmapped stat | 260 of 263 | 199 of 285 | not comparable¹ |
| Support gems with an unmapped stat | 307 of 567 | 209 of 572 | not comparable¹ |

¹ Upstream has no `SkillStatNoCalc.lua`, so its raw gem counts include every cosmetic stat.
`--gaps` on the fork itself reports 1,367 lines, because it also counts the 34 "Grants Skill" and
"Select …" tree lines (see G0).

Reading it:

- **Items held, the tree regressed.** Item-side lines are flat since the D11 snapshot (affix 143,
  unique 291, rune 81 line instances in the `--gaps` tsv). The whole rise from 892 to 1,367 lines is the 1.0 tree:
  628 new tree lines (349 notable, 173 ascendancy, 100 small passive, 19 keystone), against 116
  tree lines closed.
- **Upstream closes 215 of our 1,367 lines** (104 distinct templates; 187 of them tree lines). The
  biggest: "Add #% of maximum Energy Shield to your Stun / Ailment / Freeze Threshold" (36), "#%
  increased Decay inflicted" (10), Ready Stance (8), "if you've consumed a Frenzy / Endurance /
  Power Charge in the past # seconds" (16), "while wielding a Martial Weapon" (6), "while a Buried
  Blade is in your Presence" (6), Stealth conditions (7), Opening Blows (6), dodge-roll distance (4).
- **We read 400 of upstream's 1,744 lines** (our parser work since November, not upstream's).
- **Estimated residual after a merge: about 1,344 line instances, 821 distinct templates**, on the
  larger 1.0 data set (lines neither parser reads: 319 unique, 297 notable, 223 affix, 205 small
  passive, 168 ascendancy, 116 rune, 16 keystone). That is the real size of the next parser phase.
- **Gems:** active unmapped stats rose from 384 (window 16) to 420; support fell from 259 to 245.
  The rise is 43 new stats from the `shadow_1_0.lua` mirror (dual-wield distribution, Ambush,
  Darkness consumption, trap secondary explosions, Contingency Plan, infinite poison stacks); 7
  active and 17 support stats were wired since window 16 (Gorge flask charges, Greatwood, remnant
  chance, heavy-stun and perfect-timing endurance, Wing Blast power on stun). The window-16 blocker
  list in phase2-phase3-plan.md is therefore stale for those families.

Raw outputs of this re-measure (not kept in the repo): the fork tsv from `--gaps`, the portable
census and its two cross-probes, the residual tsv and both gem censuses. To reproduce, add a
detached worktree of `upstream/dev` and run the same census in both `src` folders.

### Gap classes the census doesn't see

The census counts lines that don't **parse**. Three other kinds of gap are invisible to it:

1. **Dead mods: lines that parse, but nothing reads the mod.** A static scan of `ModCache.lua`
   (9,537 lines, 980 mod names) finds 182 names that no string outside `ModParser.lua` mentions,
   covering about 149 cache lines. The scan is noisy, because many names are built at run time
   (`damageType.."DamageGainAs"..`, attribute pairs, resource names). Candidates worth checking:
   `ExplodeMod` (14 lines), `PhysicalDamageTakenFromAttacks` (9), `FreezeThreshold` (6),
   `LowManaPercentage`, `ManaCostAsPhysical`, `LifeCostEfficiency`, `TrapDuration`. None of these
   is confirmed dead yet.
2. **Misparses: lines that parse to the wrong mod.** Upstream `5f02803d2` ("Fix 1.0 passive wording
   regressions in ModParser") shows that the 1.0 wording breaks lines that used to parse correctly.
   The window-8 wrong-shape sweep predates 1.0 and needs a rerun.
3. **Non-mod tree and item mechanics.** Warband ascendancy choice ("Select a Warband to reveal new
   Passive Skills", "Enables a set of passives associated with the selected Skill"), "Select #
   free Weapon Mastery for each Weapon Set", the third weapon set (upstream `6d9679822`), trap
   crafting (upstream `868548716`), Hand Wraps defences (`26bed67ee`), and 1.0 uniques (the unique
   list is still the 443 pre-1.0 items on both sides; upstream generates uniques separately, see
   `f875455be`).

### Phases

Each phase ends with the verify triple from phase2-phase3-plan.md (full suite green,
`reload_check_driver.py` FAILURES 0, census delta equal to exactly what was touched), plus the
Increment 5.0 proof harness for anything the optimizer scores.

**G0. Census tooling (small, do first).**
- `CalcGaps.lua` counts 26 "Grants Skill: …" and 8 "Select …" / "Enables a set of passives" tree
  lines as unreadable. They aren't modifiers. Skip them, as the unique loop already does for
  "Grants Skill", and track them under G5.
- Report distinct templates (numbers become `#`) next to line instances. One template often covers
  10–20 nodes, so a template is the unit of parser work.
- Dead-mod census: record every mod name that `ModStore` queries (`Sum`, `More`, `Flag`,
  `Override`, `List`, `Tabulate`) while the 5.0 proof-harness fixtures run, then list cache names
  that are never queried. This replaces the noisy static scan above. Check: the list must include
  a name you just added to ModParser without a consumer.

**G1. Sync with upstream 1.0 (the biggest lever; needs a user decision).**
Gain: the 215 lines above, the 1.0 item data (+122 item affixes, +55 desecrated, +21 jewel, +59
rune effects), the 1.0 gem export, Guard support (`7406596d7`, `435fb9eb9`, `15a93cb16`), the 1.0
Decay debuff (`efee68360`), 1.0 Brutality (`e9f91f05e`), and the trigger and import fixes that
follow the export. Known conflicts to plan for:
- `CalcOffence` / `CalcPerform` / `CalcDefence` / `ModParser`: the fork changed +1,101 / +1,226 /
  +192 / +416 lines, upstream +863 / +354 / +81 / +335.
- `src/Data/Skills/shadow_1_0.lua` (4,737-line fork mirror) against upstream's 1.0 gem export.
  The mirror should go, with its fork-only wiring moved onto the exported skills.
- **Hand edits in exported skill files.** The fork changed `sup_dex/int/str.lua` by 15/22/23 lines,
  but `Export/Skills/*.txt` by only 13. Any per-gem `statMap` that lives only in `Data/Skills/*.lua`
  vanishes on the next export. Move these edits into the `Export/Skills` templates first.
- Darkness was renamed Nightguard (`842083ca7`), which touches the D-030 Eclipse Glory/Darkness
  work. Guard: our UseApproximations-gated Guard MAX model versus upstream's.
- Weapon sets: upstream's third set (`6d9679822`) versus the optimizer's swap-set logic (Inc 5.2,
  D-066).

Recommended route: merge `upstream/dev` on a branch, resolve, then run the verify triple, the proof
harness and a fresh census. Cherry-picking the 127 commits one by one costs more and still ends
with the same data conflict.

**G2. Parser pass on 1.0 wording (about 821 templates after G1).**
After G1, rank the residual with `--gaps --rank` against fresh optimizer summaries, then work by
template frequency. Templates repeated across sources (affix + notable + small passive) come first:

| Lines | Template |
|---:|---|
| 21 | Remnants can be collected from #% further away |
| 17 | Debuffs you inflict have #% increased Slow Magnitude |
| 17 | #% Surpassing chance for Slam Skills you use yourself to cause an Aftershock |
| 16 | #% increased Damage with Ambushing Skills |
| 14 | +#% Surpassing chance to Pierce a target |
| 14 | Bow Attacks have +#% Surpassing chance to fire an additional Projectile |
| 13 | #% increased Impale Magnitude |
| 13 | Shades have #% increased maximum Life |
| 12 | #% increased Pin Duration |
| 11 | #% Surpassing chance to extract an additional Impale |
| 10 | #% Surpassing Chance to create an additional Fissure |
| 9 | #% increased Shade duration / #% increased Magnitude of Daze |
| 8 | Recover # Life / Mana when Used (1.0 flask wording) |

Plain parser work (the mechanic exists): Ambush damage, Impale magnitude and max Impales, Pin and
Daze duration and magnitude, armour-break duration, the 1.0 flask wording ("Recover # Life when
Used", "#% more Recovery if used while on Low Mana", "Removes #% of Life Recovered from Mana").
Display-only (NoCalc class): remnant pickup range, gold quantity, sand-disk travel distance.

**G3. 1.0 mechanic families (engine work), ranked by residual lines.**

| Lines | Family | First step |
|---:|---|---|
| 99 | **Surpassing chance**: a chance that can go past 100%; the excess is a chance for one more (pierce, projectile, aftershock, fissure, impale extract, trap rearm, Puppet Master) | One shared rule: expected count = floor(c/100) + frac(c/100). Then route each consumer that already reads a plain "chance to …" through it. Confirm the rule from the 1.0 help text before building. |
| 84 | On kill / on hit / "Recently" | Unchanged: approximation model (Phase 4 rules). |
| 70 + 69 | Recovery; charges (consume-to-gain) | "Recover #% of maximum Life for each Endurance Charge consumed" needs a charge-consumption rate; the D-014 event channels are the base. |
| 38 | **Shades** (life, duration, damage with Shades, Spectral) | Extend the D-019 shade state model into a minion-like entity with life and a damage share. |
| 31 | **Impale** (magnitude, max stacks, extract, Spectral) | Check what upstream's 1.0 export brings, then extend the existing impale model. |
| 31 | **Boosted skills** ("Vampirically Boosted once every # seconds", Boosted AoE/damage) | Define a Boosted condition with an uptime share (config option, approximation off by default). |
| 29 | **Fragment / Detonation time** | Detonation time scales area or damage per second; needs a skill-side detonation-time stat. |
| 26 | Totems (mana cost efficiency, spell totem limits) | Mostly parser work on existing channels. |
| 20 + 20 | Traps and Hazards; Pin | Trap limit and rearm channels exist (D-031); Pin needs a condition plus an uptime share. |
| 17 | Glory (retain on use, generate per time) | Extend the D-030 glory cycle. |
| 12 | Infusion / Archon remainder | Existing infusion model. |
| ≤ 7 each | Nightguard, Buried Blade limit, Ready Stance echo, Necrotic Poison, Decay remainder, Heat | Pick up after G1, since upstream already models part of each. |

**G4. Gems after the 1.0 export.**
Rerun both gem censuses after G1 with the NoCalc list applied. Measured against upstream's data now,
the 1.0 export adds up to 485 active and 189 support stat names our global map and NoCalc list
don't cover (an upper bound: some are per-gem `statMap` entries the fork keeps in `Data/Skills`).
Clear wiring candidates among the 43 new Shadow stats, because the channel already exists:
- `contingency_plan_additional_max_number_of_active_traps`: trap limit
- `poisons_you_inflict_can_stack_infintely`: poison stack cap
- `inflict_impale_X_times_on_hit`: impale stacks
- `number_of_additional_chains_when_ambushing`: chain count, conditional
- `active_skill_projectile_count_+%_final_while_dual_wielding`,
  `num_additional_projectiles_per_darkness_consumed`: projectile count
- `support_shade_maximum_life_+%_final`, `support_shade_all_elemental_resistance_%`: after the
  G3 shade entity

Art-variation, ballistic and travel-distance stats go to NoCalc.

**G5. Tree mechanics that aren't modifiers.**
- Warband ascendancy: choose a Warband, which reveals passives and grants a skill. Check how
  `isMultipleChoiceOption` (D-051) and the tree search handle these nodes, after upstream's
  multiple-choice fixes (`8522a8184`, `e88fd1f7c`, `bc146c9db`).
- "Select # free Weapon Mastery for each Weapon Set".
- Ascendancy "Grants Skill: …" nodes (26): check that each granted skill has calculation data. The
  optimizer can only score the ones that do.
- The 12–16 unreadable keystones, each a design decision: Invocation keystone (trigger every 2 s,
  50% less Energy), Nightguard reservation (2 lines), equip a Wand with a Bow and 50% less Wand
  bonuses, Grenades with any martial weapon and the grenade flask-charge cost, damage over time
  taken more/less "in the past second", Sprint speed halved and Sprint heavy-stun buildup,
  per-monster-power recoup, Rage regeneration per Rage spent, ES-to-Mana threshold swap,
  companions using life flasks, no charge requirement for totems.

**G6. Dead mods and misparses (after G0's instrumentation).**
Wire each mod that's never queried or mark it NoCalc. Rerun the wrong-shape sweep on the 1.0 cache.

**G7. Items beyond affixes.**
Add 1.0 uniques once upstream's unique generator lands them, then rerun the unique row (40% of
uniques have an unreadable line today). Let the optimizer use the third weapon set and trap crafting
once G1 brings them. Hand Wraps defences per two levels come with G1.

**Suggested order:** G0 → G1 (user decision) → G4 census + G2 top templates → G3 Surpassing chance →
G5 Warband/keystones → G3 Shades / Impale / Boosted → G6 → G7.

## Contents

- [Re-measure and forward plan, 1.0 era (2026-12-17)](#re-measure-and-forward-plan-10-era-2026-12-17)
- [Where we stood (November 2026 baseline)](#where-we-stood-november-2026-baseline)
- [What kind of gaps these are](#what-kind-of-gaps-these-are)
- [Data sources](#data-sources)
- [Phases](#phases)
- [The approximation model](#the-approximation-model)
- [Validation](#validation)
- [Open questions](#open-questions)

## Where we stood (November 2026 baseline)

Census of the program's data on branch `build-optimizer`, November 2026. It counts entries with at
least one modifier the engine can't read, using the optimizer's coverage report
(`optimizer.CoverageReport`):

| Data | Not fully calculated | Share |
|---|---:|---:|
| Keystones | 10 of 33 | 30% |
| Ascendancy passives | 74 of 404 | 18% |
| Notables | 207 of 984 | 21% |
| Small passives | 186 of 3,074 | 6% |
| Unique items | 210 of 443 | 47% |
| Item affixes | 118 of 2,550 | 5% |
| Jewel affixes | 14 of 377 | 4% |
| Flask affixes | 24 of 78 | 31% |
| Charm affixes | 25 of 51 | 49% |
| Desecrated affixes | 55 of 388 | 14% |
| Corruption modifiers | 5 of 127 | 4% |
| Rune / soul core effects | 128 of 627 | 20% |
| Support gems with a stat that has no calculation | 307 of 567 | 54% |
| Skill gems with a stat that has no calculation | 260 of 263 | 99% |

In total there are 892 modifier lines the engine can't read (re-measured November 2026; the table below and the phases above track older numbers). There are also 500 support gem stats
and 2,594 skill gem stats without a calculation. Many of the gem stats only change visuals or geometry.

The modifier lines fall into these mechanics (one group per line, first match wins):

| Mechanic | Lines | Examples |
|---|---:|---|
| Life, mana and ES recovery, leech, regeneration | 151 | Recover 3% of maximum Life when an Enemy dies in your Presence |
| On-kill, on-hit, "every N seconds", triggers | 144 | 25% chance to Intimidate Enemies for 4 seconds on Hit |
| Endurance, frenzy and power charges | 113 | Attacks consume an Endurance Charge to Critically Hit |
| Ailments | 102 | Ignites you inflict spread to other Enemies within 1.5 metres |
| Elemental Infusion and Archon | 87 | Every 5 seconds, gain a Verisium Infusion |
| Minions, companions, totems | 62 | Gain 3% of Damage as Chaos Damage per Undead Minion |
| Stun, daze, block, parry, Guard | 60 | Gain Guard equal to 10% of missing Energy Shield when you Dodge Roll |
| Spirit, reservation, auras, Presence | 43 | Remnants you create affect Allies in your Presence |
| Movement, sprint, dodge roll | 31 | Dodge Roll avoids all Hits |
| Ground surfaces, curses, shapeshifting, Thorns, flasks, utility, other | 83 | Chance to deal your Thorns Damage to Enemies you Hit |
| Not in a mechanic group | 515 | Lightning Skills Chain +1 times; Take 30% less Damage from Hits |

## What kind of gaps these are

Very few of the gaps are missing data. The game data PoB2 needs is already in `src/Data`: values,
tiers, per-level gem stats and stat texts. What's missing falls into four kinds, from cheapest to
most expensive:

1. **Parser gaps.** The engine already models the mechanic but doesn't recognise the text.
   - About 300 lines have no condition attached, such as "Lightning Skills Chain +1 times",
     "Projectiles from Spells Fork" and "Take 30% less Damage from Hits".
   - 43 lines are fragments of modifiers that span two lines and are read as two halves, such as
     "...gain Onslaught for 3 seconds when you kill an" / "Enemy".
   - 24 lines use negative ranges like "(-15-15)% reduced Cast Speed".
   - Fix: patterns in `ModParser.lua`. No new data is needed.
2. **Gem stats without a stat map.** The stat and its values per level are exported, but no
   `SkillStatMap` or `statMap` entry turns them into modifiers.
   - About 900 of the 2,594 skill gem stats look visual or geometric (art variations, radii,
     display stats) and only need to be marked as such.
   - The rest need a mapping, and some need a new engine mechanic (kind 3).
3. **Missing mechanics with known rules.** Infusion and Archon, charge generation, Guard, Thorns,
   recovery on events, ailment spread, Presence. The numbers are in the data. The rules come
   from patch notes, the in-game help texts and community testing. Each one needs engine code in
   `CalcOffence` / `CalcDefence` / `CalcPerform` and usually a configuration option.
4. **Behaviour-dependent effects.** On kill, on hit, on dodge roll, "every N seconds", chance to
   gain a buff. The rule is exact, but how often it fires depends on how the build is played
   (kill rate, enemies nearby, boss or mapping). PoB has no fixed answer for these. They need the
   [approximation model](#the-approximation-model).

## Data sources

| Source | What it gives | Use |
|---|---|---|
| **PoB2's own exporter** (`src/Export`) | Reads the game's bundled `.datc64` tables and stat descriptions from a local install and writes `src/Data`. Raw stat IDs, per-level values, mods, tiers, tree | **Main source.** We already data-mine ourselves. Re-run it for every game patch, and extend `src/Export/Scripts` when a table we need isn't exported yet (e.g. buff definitions) |
| dat-schema ([poe-tool-dev/dat-schema](https://github.com/poe-tool-dev/dat-schema)), [poe-dat-viewer](https://github.com/SnosMe/poe-dat-viewer) | Community schema of the dat tables; the viewer supports PoE2 `.datc64` | Find columns and tables our `spec.lua` doesn't read yet |
| [poe2db.tw](https://poe2db.tw/us/) | The same game files rendered as HTML. Per-level tables, hidden stats, version history | **Checking only.** It has no API, and its content is CC BY-NC-SA, so no bulk scraping. It adds no formulas we can't get from our own export |
| [poe2wiki.net](https://www.poe2wiki.net/) | Cargo tables (e.g. `skill_stats_per_level`) and mechanic pages written by players | Mechanic descriptions and test results. The site blocks automated requests, so it's for reading by hand |
| Patch notes, developer posts, in-game help texts | The stated rules of mechanics | Source for kind 3 |
| Measurement in the game | Actual damage, uptime, recovery | Calibrating kind 4 and checking kind 3 |

**Key limitation.** The game files hold values and texts, not formulas. Many rules live in the
game's code, often on the server. They can't be data-mined. They come from statements and
measurement, and that's true for poe2db as well.

**Rules.**
- Only read local game files offline, the way the exporter does today.
- Don't touch the running game or undocumented web endpoints. GGG's developer docs list those as
  Terms of Use violations.
- Datamined content can include decoy assets, so a new mechanic only goes in once a patch note,
  a help text or a measurement confirms it.

## Phases

Every phase finishes with one runnable check: a spec in `spec/System` or a census number that has to
go down.

### Phase 0: Gap tracker (done)

- `python OptimizeBuild.py --gaps [lines.tsv]` (run in `src`, script `src/CalcGaps.lua`) prints
  the counts above and the count per mechanic group. With a file name, it also writes every
  unreadable line with its source (unique, passive, affix, rune) and mechanic group.
- `--rank <results folder>...` ranks the lines by impact: it reads every optimizer summary (`*.txt`) under the
  folders, matches their *Strong options the engine could not fully evaluate* and *Parts of this build the engine does
  not calculate* lines to the census (numbers and ranges become `#`), and appends the columns seen in builds, strong
  option, best readable part, data frequency and score to the tsv (sorted by score). Score = seen in builds x 3 +
  strong option + data frequency / 10 (a notable or keystone row counts 5 in the frequency). A line counts once per
  summary. To rerun: `python OptimizeBuild.py --gaps lines.tsv --rank <folder>...`; check with `--gaps --selftest`.
- Current to-do order (top 30 of 1,040 lines, November 2026; summaries from top100, top100b, survival, survival2,
  tank_approx, archon_dps, archon_dps2). Strong option counts are inflated, as stage 1 and stage 2 list the same
  build; read them as a ranking, not as a count of builds.

| Score | Seen | Strong | Group | Line |
| ---: | ---: | ---: | --- | --- |
| 833.0 | 173 | 305 | Other | (10-15)% reduced Slowing Potency of Debuffs on You |
| 595.5 | 185 | 40 | Other | Offerings cannot be damaged if they have been created Recently |
| 330.1 | 0 | 330 | Thorns | Gain Physical Thorns damage equal to 8% - 12% of maximum Life |
| 327.2 | 0 | 327 | Movement, sprint, dodge roll | Your speed is Unaffected by Slows while Sprinting |
| 320.2 | 0 | 320 | Other | Deal 10% of Overkill damage to enemies within 2 metres of the enemy killed |
| 320.1 | 0 | 320 | Ailments | Drop Ignited Ground while moving, which lasts 8 seconds and Ignites as though dealing Fire Damage equal to 10% of your maximum Life |
| 318.6 | 0 | 318 | Minions, companions, totems | You can have two Companions of different types |
| 217.3 | 0 | 215 | Other | Meta Skills gain (10-16)% increased Energy |
| 214.5 | 0 | 214 | Other | Echoed Spells have 25% increased Area of Effect |
| 192.0 | 0 | 191 | On kill, on hit, triggers | Attacks have 10% chance to Maim on Hit |
| 190.5 | 0 | 190 | Minions, companions, totems | 50% increased Minion Damage while you have at least two different active Offerings |
| 188.1 | 0 | 188 | Other | Take (25-100)% of Mana Costs you pay for Skills as Physical Damage |
| 187.5 | 0 | 187 | On kill, on hit, triggers | Invocation Skills cannot gain Energy while Triggering Spells |
| 187.5 | 0 | 187 | On kill, on hit, triggers | Invocation Skills instead Trigger Spells every 2 seconds |
| 187.5 | 0 | 187 | Other | Invoked Spells consume 50% less Energy |
| 185.1 | 0 | 185 | Other | Critical Hits cannot Extract Impale |
| 185.1 | 0 | 185 | Other | Critical Hits inflict Impale |
| 181.1 | 0 | 181 | On kill, on hit, triggers | Sacrifice (5-15)% of maximum Life to gain that much Energy Shield when you Cast a Spell |
| 177.5 | 2 | 170 | On kill, on hit, triggers | (20-39)% chance to build an additional Combo on Hit |
| 176.1 | 0 | 176 | Other | 10% of Physical damage dealt by your Hits causes Blood Loss |
| 155.5 | 0 | 155 | Other | 20% chance for Damage of Enemies Hitting you to be Unlucky |
| 155.5 | 0 | 155 | Other | 40% increased Projectile Damage with Spears while there are no Enemies within 3m |
| 149.1 | 0 | 149 | Charges | Gain a random Charge on reaching Maximum Rage, no more than once every (3-6) seconds |
| 136.1 | 0 | 136 | Flasks, charms | (25-50)% increased Corrupted Charms effect duration |
| 120.3 | 40 | 0 | On kill, on hit, triggers | Alternating every 5 seconds: |
| 114.2 | 0 | 114 | Ailments | Enemies in your Presence are Ignited as though dealt 100 Base Fire Damage |
| 111.2 | 37 | 0 | Other | Maim on Critical Hit |
| 110.2 | 0 | 110 | Other | 250% of Melee Physical Damage taken reflected to Attacker |
| 109.2 | 0 | 109 | Other | Gain 10 Rage when Critically Hit by an Enemy |
| 108.5 | 0 | 108 | Other | Volatile Power also grants 1% increased Critical Hit chance per Volatility exploded |

- Output: a sorted to-do list, and numbers that show progress after every phase.

### Phase 1: Parser gaps (about 370 lines, low risk)

Defence lines first (Guard, recoup, stun threshold, block, damage taken, armour break, resistances).

Progress:
- First defence pass done. Now parsed: stun threshold and evasion while parrying or with the shield raised,
  block with a raised shield, leech rates, flask recovery, recoup during flask effect, dodge-roll conditions,
  physical damage taken as cold or lightning, and negative ranges that roll to 0.
- New config options: *Are you Parrying?* and *Is your Shield raised?*.
- Recovery on kill (including "when an Enemy dies in your Presence") is the first approximation.
  Keeper of the Arc's alternating "less Damage from Hits" counts half, as an approximation.
- Census: 1,391 → 1,352 unreadable lines.
- Second defence pass, with new engine code:
  - **Recoup:** of damage prevented by armour and physical reduction, of deflected hits, and of damage
    blocked (as mana); "increased speed of Recoup Effects" applies to every recoup.
  - **Guard:** a buffer in front of Life and ES, capped at maximum Life (or ES), with a
    *Do you have Guard?* option. Only the largest source counts, an assumption until tested in the game.
  - **Approximation-only:** Guard from events, and chance to Avoid Death from Hits (capped at 99%).
  - Census: 1,352 → 1,309.
- Optimizer: survivability score (damage^(1−w) × effective HP^w) and an approximations option.
  Effective HP is a hit pool, so recovery doesn't raise the score yet. That needs its own term.
- Still open: Armour Break, Dodge Roll, leech and flask overflow, Guard from sacrificed life, and
  life-flask-based Guard.
- Third pass:
  - **Wrapped modifiers:** modifiers the game wraps over two lines are read as one, on the tree, items
    and in the census. A line that is understood on its own is never given up for a continuation.
  - **New patterns:** chain and fork for spells and lightning skills, mana cost efficiency of spells,
    and "Equipment has no Attribute Requirements".
  - **Archon Buffs:** effect scaling of "Archon Buffs also grant", "while affected by an Archon Buff",
    and recovery-period modifiers, with an *Are you affected by an Archon Buff?* option. With
    approximations on, the uptime is duration / (duration + recovery period). Duration and recovery
    period default to 10 s each, a guess; the real values come from the buff definitions.
  - **Elemental Infusion supply**: see Phase 3.
  - **Data re-export** against the live game (Forbidden Rites): skills, mods, uniques, stat descriptions,
    soul cores and the tree are unchanged.
  - Census: 1,309 → 1,170.
- Fourth pass: Archon values and Elemental Infusions, from the live game data
  - **Data:** the exporter writes the Archon Buff templates (10 s duration and each buff's own stats) to
    `data.archonBuffs`; infusion constants (3 per element, 20 s, remnants 12 s) were already in
    `data.gameConstants`. The Archon recovery period isn't in the game data and stays a configurable guess.
  - **Archon Buffs** apply their own stats (25% more spell damage of their element, conversion, more ailment
    chance, Undeath minion damage, Nature plant damage and duration, Chayula physical and chaos damage),
    with an *Archon Buff* choice in the configuration.
  - **Elemental Infusions:** exact counts per element in the configuration, capped at the maximum. With
    approximations on, the Calcs tab also estimates remnant generation, consumption, infused share and
    average stacks; the second pass (Phase 4) feeds the average stacks to the counts left empty.
  - **Known limits:** Siphon Elements counts as a buff on you (as in the game). Archon of Undeath's Command
    cooldown has no effect yet (no Command skill condition). With several Archon sources the first one is
    used. Whether increased Archon effect scales the conversion is untested.
  - Census: 1,170 → about 1,126.
- Fifth pass ("Other" group, 994 → 973 unreadable lines, Other 465 → 453): Armour Break sources, Rage gained on any event,
  damage / crit chance per time pierced, two additional Projectiles while moving, Chaos taken as a random element,
  enemies on full life can't evade, and stun / chill immunity conditions. Most of the rest of the group needs a new
  mechanic: Slow Potency / Magnitude, Remnants, Meta-skill Energy, Glory, chance-based Fork / Maim, Impale (a legacy
  PoE1 stat the engine zeroes) and non-calculation lines (crafting, fishing, gold).

- Join modifiers that span two lines before parsing.
- Accept negative ranges.
- Add `ModParser.lua` patterns for unconditional lines whose mechanic the engine already has
  (chain, fork, pierce, "less damage from hits", armour break, slow magnitude, ...).
- Check: a spec with one line per pattern, which must parse to the expected modifiers. The census
  count must drop.

### Phase 2: Gem stats (about 3,100 stats, mostly mechanical)

- Mark the visual and geometric stats as having no effect on the calculation, in a list next to
  `SkillStatMap.lua`, so they leave the census.
- Map the remaining stats that correspond to existing mechanics. Start with support gems: there
  a missing stat usually means a missing effect.
- Re-run the exporter for the current game version first, so the mapping isn't done against
  stale data.
- Check: the gem lines of the census, plus spot checks of per-level values against poe2db.

Progress:
- **Triggers by meta skills' Energy** (November 2026, `metaEnergyTrigger` in `CalcTriggers.lua`). PoB2 had the player's trigger
  calculation switched off (`CalcPerform`, "TURNING OFF CALC TRIGGERS"), so a Spell socketed in a meta skill is calculated as if
  self-cast. **With Use approximations on**, `calcs.triggers` now runs for the player when the main skill is triggered by a meta
  skill (`triggered_by_generic_ongoing_trigger`), through PoB's existing trigger handler (source rate, cooldown cap, breakdowns).
  It is an approximation as a whole because the Energy rule for Critical Hits, Melee Hits and Ignites couldn't be verified (no
  source states it); approximations off keep the self-cast rate and damage exactly as before. Rules, from the skill and stat
  descriptions:
  - A trigger needs 1 Energy per 10 ms of base cast time of every socketed Spell together and triggers all of them, so each one
    triggers at Energy per second / that total. "Refund half of Energy spent" with chance r makes a trigger cost 1 − r/2 of it.
  - Energy beyond the maximum is lost. Meta skills whose maximum is that total trigger at most once per event (refund or not).
    Invocations store up to 500 and spend it when used: at most floor(500 / total) triggers per use, one use per cooldown (0.2 s,
    tick-rounded); a total above their maximum never triggers.
  - Energy per event = the gem's base × the enemy's Power (poe2db Monster_Power: 20 with the boss options, 5 with *Is the enemy
    Rare?*, otherwise 1; magic 2 has no option) × increased / more Energy (`energy_generated_+%`, Boundless Energy, "Meta Skills
    gain N% increased Energy", "Energy Generation is doubled"); Critical Hits, Melee Hits and Ignites also × the percentage of the
    enemy's Ailment Threshold they deal, read as a number (5% → ×5).
  - Event rates from the build's skill with the highest hit rate (Full DPS skills first, the main skill's weapon set, never an
    unused Default Attack): Cast on Critical (Critical Hits), Cast on Elemental Ailment and Elemental Invocation (Shocks, Ignites),
    Fire Spell on Melee Hit and Thundergod's Wrath (Melee Hits), Spellslinger (Spells cast, by their base cast time); Cast on
    Melee Kill and Reaper's Invocation (kills per second, Power 1, with a Melee Attack in the build), Cast on Block and Curse on
    Block (enemy hits on you per second × block chance). Without a skill that gives Energy the Spell triggers 0 times, with a
    message.
  - Also mapped: the less / more damage of triggered Spells (`trigger_meta_gem_damage_+%_final`, Cast on Critical's 20% less),
    only while the Spell is triggered.
  - Not modelled (no event rate in PoB): Freeze, Stun and Heavy Stun, Dodge Roll, Charm use, Minion death, Energy Shield damage
    (Barrier Invocation), mana spent (Feral Invocation), "Invocation Skills instead Trigger Spells every 2 seconds" and its
    keystone partners, "8% increased Energy for each Critical Hit you've dealt with Spells Recently". The supports that trigger
    their own skill on an event: see the next item.
  - Cost: each candidate source skill is one extra calculation, once per evaluation (its passes and its Full DPS pass share the
    source rates); the heap stays flat. Check: `spec/System/TestTriggers_spec.lua`. In-game checks: see Phase 6.
  - Census: support gems with an unmapped stat 291 → 287 (Boundless Energy I/II, Energy Capacitor, Energy Retention), unreadable
    lines 974 → 943 (Energy lines: "Meta Skills gain N% increased Energy", refund chances, "Energy Generation is doubled").
- **Supports that trigger their own skill** (November 2026, `supportTrigger` in `CalcTriggers.lua`). The skill a support grants (Mana
  Flare, Doom Blast, ...) was calculated as if self-cast: Mana Flare and Doom Blast once per second, Fiery Death's explosion once per
  second, Volcanic Eruption at the weapon's attack rate; Coursing Current and Static Shocks (no cast time) at 0. **With Use
  approximations on** (like the meta skills' Energy, `calcs.triggers` only runs for the player then; off is bit-identical), the granted
  skill triggers at the event rate of the skill it supports in the same group, through PoB's trigger handler (cooldown cap on server
  ticks, breakdowns). Rules, from the support and skill descriptions:
  - Source: the group's supported skill with the most triggering events per second; never a triggered skill (a support on a
    meta-triggered Spell gives 0, with a message). Two supported skills in one group count only the larger event rate, a deliberate
    choice: PoB calculates one skill used at a time, and a sum would let one cast trigger twice. Chance per event = the support's chance
    (Fiery Death 60%) x the granted skill's own "triggered by" chance (100%). No supported skill, or one without the event: 0 triggers,
    with a message.
  - Mana Flare: Critical Hits per second. Coursing Current, Static Shocks: Hits x Shock chance. Fan the Flames I / II, Volcanic Eruption:
    Hits x the share of time the enemy is Ignited (1 with *Is the enemy Ignited?*, else 1 − e^(−Ignites/s × Ignite duration) from the
    source's own Ignites). Fiery Death ("enemies it Ignites"): kills per second x that share, 0 for a source that can't Ignite even
    with *Is the enemy Ignited?* (its explosion is 10% of the configured enemy's Life, a boss's by
    default, not the pack monster that dies: unchanged). Impending Doom's Doom Blast ("when the Curse expires"): one per Curse
    duration, at most the curse's cast rate.
  - Living Lightning I / II: triggered by Hits of the supported skill that deal Lightning damage (a source without Lightning damage: 0
    triggers). Its Minions are counted in Full DPS: triggers per second (capped by the 0.2 s cooldown) x the Minions' 30 s duration, at
    most the limit (5 / 8); the Minion's own output is one Minion's. Approximations off: one Minion, as before. The export has the
    cooldown and stored uses of the single level skill on level 1 only (Living Lightning II), so the skill falls back to its level 1
    row for them.
  - Cooldown: with stored uses (Coursing Current 6, Static Shocks 3, Fan the Flames 5, Doom Blast 7) min(rate, 1 / cooldown); with one
    stored use (Mana Flare, Volcanic Eruption) PoB's cooldown alignment simulation, at most the event rate; without a cooldown (Fiery
    Death) every event.
  - Cost: each source skill is one extra calculation per evaluation; three support-triggered skills in Full DPS cost about 30-50% more
    per evaluation (measured in review). The heap stays flat.
  - The granted skill's damage stays its own skill's DPS (Full DPS adds it when its group is included); the supported skill's Combined
    DPS is unchanged, as for PoB's other triggered skills.
  - Also fixed: the Full DPS result cache reused a meta- or support-triggered skill's result when only its source skill changed (the
    gem-sorting fast path); with approximations on those skills are now always recalculated, and the fast path's reused environment
    gets a fresh override per call, so the source rates cached per evaluation don't outlive one hovered gem. PoE1's Vixen's Entrapment
    branch no longer runs for Doom Blast (an error that silently showed the curse instead), and PoE1's *Doom Blast Trigger Source*
    option is gone (it changed nothing in PoE2).
  - Not modelled, with the reason: Elemental Discharge (its damage stats, % of Intelligence, aren't mapped, and the ailments it consumes
    come from other skills), Corrupting Cry I / II, Paquate's Pact, Decaying Hex (damage over time debuffs: PoB treats a debuff as
    applied, so the rate changes nothing), Skittering Stone I / II (its Minion isn't in the exported data, so there is no damage to calculate), Crater, Brambleslam, Caltrops, Burning Inscription, Accelerated Growth I / II (ground objects and Hazards whose
    hits per object PoB doesn't model), Frozen Spite, Bone Shrapnel, Eonyr's Thunder (kills of Frozen, Pinned or Electrocuted enemies:
    no rate for those states), Xibaqua's Rending (corpses), Electromagnetism, Haemocrystals, Flame Pillar, Battershout, Runeforged
    Blades, Armour Explosion (consume ailments or Fully Broken Armour, no rate), Tawhoa's Tending, Bursting Plague (deaths of totems
    and poisoned enemies), Barbs,
    Quill Burst (Thorns retaliations), Charged Mark, Hayoxi's Fulmination, Poison Spores, Creeping Chill, Trickster's Shard, Catalysing
    Elements, Wind Wave, Stomping Ground (no event rate in PoB). Concussive Runes' skill isn't in the exported data; Delayed Reaction
    doesn't grant a skill.
  - Passive node trigger (same handler): Stormweaver's Elemental Storm triggers on the Critical Hits of the Spell with the most in the whole build, not the
    group (`supportTriggerOnSpellCrit`, see the skills-without-damage section below); `spec/System/TestNodeTriggers_spec.lua`.
  - Check: `spec/System/TestSupportTriggers_spec.lua`. In-game checks: see Phase 6. Census: support gems with an unmapped stat
    287 → 279 (Mana Flare, Coursing Current, Static Shocks, Fan the Flames I / II, Volcanic Eruption, Fiery Death, Impending Doom).

### Phase 3: Missing mechanics, in order of impact

Order by the Phase 0 ranking. The census suggests this order:

1. **Elemental Infusion and Archon** (87 lines, mostly on the tree). These are central to caster
   builds, and the top optimizer builds are casters.
   - Archon done (November 2026): an *Are you affected by an Archon Buff?* option applies "Archon Buffs also
     grant ..." (scaled by the effect of Archon Buffs) and "while affected by an Archon Buff" lines. With
     approximations on, an Archon source gives the "also grant" part an uptime of duration / (duration + recovery
     period), from *Archon Buff duration* and *Archon recovery period* inputs (10 s each, a guess: the base values
     and what each Archon Buff grants by itself aren't exported yet, see Phase 5).
   - Census: 1,309 → 1,261; Infusion / Archon 87 → 39.
   - Archon Buffs' own effects and Elemental Infusion (November 2026), from the exported buff templates and game
     constants (Phase 5):
     - An *Archon Buff* choice (Elemental, Flame, Ice, Lightning, Undeath, Nature, Chayula; by default the one your
       Archon source grants) applies the buff's own stats: more spell damage of its element and conversion to it, more
       ignite / shock chance and freeze buildup with spells, more minion damage and Command cooldown recovery (Undeath),
       plant damage and duration (Nature), more physical and chaos damage and Wither (Chayula). The effect of Archon
       Buffs scales them, an assumption from the wording. The base duration (10 s) comes from the data; the recovery
       period isn't in the data and stays a 10 s input. Not modelled: Overgrown chance, plant and temporary minion
       limits, Chayula's tornado.
     - *# of Fire / Cold / Lightning Infusions* set `Multiplier:<Element>Infusion`, capped at 3 per element plus
       "maximum ... Infusions" (each infusion buff has its own maximum); the Inhibitor support counts infusion types.
       Infusion duration is 20 s, raised by "Elemental Infusion duration".
     - With approximations on and a count left empty, the average infusions and the share of infused casts of the main
       skill are estimated from Remnant generation (Siphon Elements' chance on ignite / freeze / shock, a per-element
       *Infusion Remnants/s, other* input, remnant conversion keystones, extra remnants and infusions on pickup,
       Verisium every N s) and consumption (casts of a skill that consumes the infusion, less the chance to not remove
       it). The rates come from the offence calculation, so the second pass (Phase 4) feeds the average stacks to
       `Multiplier:<Element>Infusion`; the infused share is reported only (PoB has no infused skill variants).
     - Census: 1,171 → 1,126; Infusion / Archon 35 → 4 (Infernal Flame, minion Archon, Power Charge on consumption).
2. **Charges**: generation, consumption and "per charge" effects (113 lines).
   - Done (November 2026), rules from the stat descriptions:
     - **Exact, from the configured charges:** Nebuloch's "Attacks consume an Endurance Charge to Critically Hit" (attacks always crit with
       an Endurance Charge to spend), Redflare Conduit's "lose all Power Charges on reaching maximum" (at most maximum - 1), Conduit and its
       rune versions (the charges go to allies, so you have none). "Per charge", "while at maximum" and maximum-charge lines were already read.
     - **Approximation (Use approximations on, "Do you use ... Charges?" left unchecked):** charges gained per second from "chance to gain a
       ... Charge on kill / Hit / Critical Hit", Resonance's swapped types, additional charges per gain, "instead gain up to maximum", and the
       main skill's consumption (less "chance to not remove Charges"). Average charges ≈ min(maximum, gain rate × duration); for a consuming
       main skill, charges per use ≈ min(maximum, gain rate × time between removing uses), and charges consumed Recently (4 s). With
       Nebuloch an attack main skill spends one Endurance Charge per crit: the share of attacks that crit ≈ min(1, gain rate / attack rate)
       (the exact 100% applies only to a configured count).
     - The kill-based part feeds the charge count, before offence, for charge types the main skill doesn't consume. Hits, critical hits and
       uses are only known after offence, so the second pass (Phase 4) feeds the full estimate: the count (charges per use for a consuming
       main skill), the charges consumed Recently, and Nebuloch's share as crit chance.
       Per-charge modifiers count whole charges (multipliers are floored), so a fractional average counts its integer part.
     - Not modelled: charges on Stun (non-Heavy), Low Life or maximum Rage and from charm use (no event rate), recovery per consumed
       charge (Phase 3 item 3), Elemental / Chaotic Surge triggers, charge sharing with allies. (Heavy-Stun, armour-break
       and on-block charge gains are built approximations - see the Engine E1 increments; on-stun Wing Blast is wired but
       structurally zero until the primed-enemy event model.)
     - Census: 1,126 → 1,076; Charges 105 → 55 (the rest are mostly flask, charm and Energy Shield Recharge lines the group's word match catches).
3. **Recovery on events**: on kill, in Presence, leech variants (151 lines). Started early, as the
   first user of the approximation model: on-kill recovery uses the kills-per-second rate.
4. **Ailments**: spread, magnitude and duration interactions (102 lines).
   - Done (November 2026), rules from the stat descriptions:
     - **Exact:** increased chance to Poison / inflict Bleeding, "Chance to Poison is calculated from your base chance to inflict Bleeding
       instead" and the reverse (the other ailment's flat chance), Magnitude of Elemental Ailments with Spells (Ignite, Shock, Chill; spell
       Ignite only), Elemental Ailment Application (Ignite and Shock chance, like "chance to inflict Elemental Ailments"; whether it raises
       Freeze Buildup is untested), "<type> Damage from Hits also Contributes to Flammability and Ignite / Chill Magnitudes", Freeze Buildup
       with Empowered Attacks, minions' Magnitude of Damaging Ailments, "Enemies Ignited by you permanently take ... Fire Damage" (new
       *Seconds of ignite on enemy?* option, like the chill and freeze ones), "Enemies standing on Chilled / Ignited Ground take ..." (new
       *Is the enemy on Ignited Ground?* option), "Projectiles Pierce all Ignited enemies", Become Ignited on Critical Hit (Fire degen
       while *Are you Ignited?*).
     - **Approximation (Use approximations on):** aggravating Bleeding on Hit, on Critical Hit, with Empowered Attacks and "older than N
       seconds". A Hit aggravates the Bleeding instances on the target for the rest of their duration D (100% more damage), and the
       strongest instance deals damage, so the share is the chance that an aggravated instance is alive: 1 − e^(−a·(D − N)) for "older
       than N" (a = Bleeding applied per second) and 1 − e^(−r·D) for chances on Hit / Critical Hit (r = hits/s × chance per hit),
       combined as independent. Hit rates are known inside offence, so this feeds Bleed DPS directly (Calcs tab, Bleed: *Aggravated
       (approx.)*). The Malady support's base chance swap is mapped too.
     - **Pack only (Use approximations on, new *Enemies near the target* input, 3 by default, a guess):** Ignite spread gives *Pack DPS
       (approx.)* = Ignite DPS × (1 + enemies near the target); Shock spread gives the average Shocked enemies near the target,
       enemies × (1 − e^(−chance × Shocking Hits/s × Shock duration)). Neither changes single-target DPS or the optimizer score.
     - Not modelled: ailments on you (chill from damage taken, reflected Poison / Ignite, immunity windows, Electrocute immunity), Volatility,
       Rage on Ignite, Shatter,
       "per Enemy Ignited / Frozen in the last 8 seconds", Withered not expiring, aggravated Ignites, Beasts (no enemy type option).
     - Census: 1,076 → 1,040; Ailments 98 → 65.
5. **Guard, block, stun and parry** (60 lines). Moved forward with the defence work. The optimizer
   doesn't score defence yet, which needs a survivability score as well as damage.
6. **Thorns, ground surfaces, shapeshifting, Presence effects.**
   - Thorns, Overkill and Ignites not caused by your Hits done (November 2026), rules from the stat descriptions:
     - **Exact:** Physical Thorns damage equal to 8% - 12% of maximum Life, per Runic Plate (new *# of Runic Plates* option, at most 4
       from Runic Tempering's `runic_tempering_max_runes`), Lucky Thorns against Fully Broken Armour, and Thorns on melee Hits ("N% chance
       to deal your Thorns Damage to Enemies you Hit with Melee Attacks", "... you Critically Hit with Melee Attacks"). A Thorns hit is the
       hidden Thorns skill's Average Damage; on-hit Thorns DPS = chance per landed Hit x Hits per second x that damage. It is damage of the
       main skill's Hits on the target, like Impale, so it is added to Combined DPS and Full DPS (and so to the optimizer's score); shown as
       *Thorns on Hit DPS* (Calcs tab, Other Effects; sidebar). Totems and other proxies don't count, and a combined hit of both weapons is one
       Hit. The Thorns damage comes from a second calculation with the Thorns skill as main skill (with the candidate's override and the
       optimizer's cached base databases), only for skills with these lines: about 1.5x the time of an evaluation for those builds. A
       calculation without a MAIN pass (optimizer candidates) adds the Thorns skill without its group when the candidate brings the first
       Thorns damage. Also fixed: Thorns from "0.08% of Item Armour on Equipped Body Armour" (decimal percentages).
     - **Approximation (Use approximations on):** Thorns retaliating against Hits you take, at *Enemy hits on you per second* (2 by default,
       a guess) x 1/2 (assumed Melee share; every Hit with "Thorns can Retaliate against all Hits"). This replaces the Thorns skill's speed
       (so speed modifiers don't scale it; without approximations it keeps PoB's 1 hit/s placeholder) and shows as that skill's own DPS, never
       in another skill's Combined DPS.
     - **Pack only (approximations on):** "Deal N% of Overkill damage to enemies within 2 metres of the enemy killed": *Overkill Pack DPS
       (approx.)* = kills/s x half an average landed Hit x N% x enemies near the target.
     - **Per affected enemy, outside Combined DPS:** "Enemies in your Presence are Ignited as though dealt N Base Fire Damage" and the Ignited
       Ground of "Drop Ignited Ground while moving ... equal to N% of your maximum Life": N x 20%/s (IgniteHitDamagePercentPerMinute) x Ignite
       Magnitude x the enemy's Fire resistance and damage taken. The base isn't scaled by your damage modifiers (unclear from the texts). An
       enemy has one Ignite, the strongest, so these don't add to the main skill's Ignite.
     - Not modelled: Thorns on Stun (no stun rate), Thorns retaliation cooldowns, Overkill's armour mitigation, charm-created Ignited Ground.
     - Census: 1,040 → 1,028; Thorns 8 → 1, Ailments 65 → 62, Other 467 → 465.
7. **Minions, companions, totems** (59 lines). Done (November 2026), rules from the stat descriptions and skill data:
   - **Exact, from the skills in the build:** counts of persistent Minions (`Multiplier:PersistentMinions`, a skill without a limit is one
     Minion, a pool with a limit counts its limit), Undead Minions (`CreatesUndeadMinion` skills) for "Gain N% of Damage as Chaos Damage per
     Undead Minion", different active Offerings (the Bone, Pain and Soul Offering skills, for "50% increased Minion Damage while you have at least
     two different active Offerings"), and different Companions (for "15% increased Damage per each different Companion in your Presence").
     *Companion limit:* one, "You can have two Companions of different types" makes it two (the keystone and Yriel's Fostering don't add up),
     "any number" unlimited. The stat descriptions give no base, so one is read from that wording (`ponytail`). The main skill's Companion gets
     a slot first, then the skill list order decides; Wild Protector's Bear Spirit takes none (its description). PoB can't switch a skill off, so
     a Companion past the limit still calculates its own skill; it only stops counting as one of "your Companions" (types, persistent types,
     persistent Minions). The same Minion from two socket groups counts once. "Minions Revive 35% faster if all
     your Minions are Companions" looks at the persistent Minion skills only. "Your Totem Limit is doubled" is 100% more of the total Totem
     limit (also of the additional Totems; Ballistas are Totems).
   - **Exact, from the configuration:** *# of different active Offerings*, *# of Undead Minions* (the Skeleton skills have no limit stat in the
     current data, their number depends on Spirit), *# of different types of dead Companions* ("Companions deal 10% more Damage for each ..."),
     *Have your Minions Revived Recently?* (Gigantic, 20% more Life and Damage), *Is the enemy a Beast?* (Culling Strike against Beasts with a
     Companion in your Presence; *# of different Companions (if not all)* overrides the Companion count), the existing *Has a Minion Died Recently?* now also drives "Gain Onslaught / Arcane Surge when a Minion Dies".
     Also read: Minions' Surpassing chance for an additional Projectile, "Every five Rage also grants ... Minion Attack Speed", Companions in
     your Presence (resistances, extra Damage of a random Element, Onslaught while Shapeshifted: all need the Companion in your Presence),
     Minions Break Armour (like Anvil's Weight it only enables *Is enemy Armour Broken?*, the amount isn't calculated), reduced Reservation
     Efficiency of Undead Minion skills, Minions Revive slower, and Totem placement range (no effect on the calculation).
   - **Approximation (Use approximations on and a Minion that can die, new *Minion deaths per second* input, 0.1 by default, a guess):** Onslaught (4 s) and Arcane
     Surge (10 s, the support's `support_arcane_surge_base_duration_ms`; the Minion death text gives none) gained when a Minion dies are up
     1 − e^(−deaths/s × duration) of the time (`calcLib.approxUptime`). Like the Archon buff, only their own bonuses are averaged: a flag can't
     be scaled, so "while you have Onslaught" lines count only when the *Minion died recently* option makes it certain. "Recover N% of maximum
     Life when one of your Minions is Revived": n persistent Minions each die at d = deaths/s / n and need the revival time T (7.5 s, shortened by
     "Minions Revive faster", or the main skill's own base revival time) before they can die again, so they are revived n × d / (1 + d × T) times per second
     (`calcLib.approxRateWhileUnaffected`); *On Minion Revival (approx.)* in the Life section. Both are known before offence, so they don't use
     the second pass.
   - **Not modelled** (PoB has no model of what kills or heals Minions, Totems and Offerings, and assumes enabled skills are up): "Offerings
     cannot be damaged if they have been created Recently" and Offering life, chances to revive Minions (on a Command skill, on kill, when an
     Offering expires; the only effect of a revival in PoB is the recovery above), Minion and Companion recovery (Life Flask and leech sharing,
     "cannot Die while affected by a Life Flask"), Totem life, regeneration, recoup and death rules, Totems only using Skills when you fire an
     Attack Projectile, Volatility and Runic Ward on Minion death (Volatility isn't modelled), Gruelling Madness, Melee Splash, Rage on Hit of
     Companions, Onslaught on hitting Marked targets (the parse shape is closed — see the onslaught-on-hit section below — but the duration/uptime is
     still not modelled, the Minion's Hit rate is unknown), Low Runic Ward (no condition for it).
   - Census: 1,028 → 994; Minions, companions, totems 59 → 25.

### Census re-measure and triage (November 2026, second pass of the census)

The gap inventory was re-measured with `python OptimizeBuild.py --gaps` and ranked against the
22 optimizer builds the user has evaluated (the never-tried batch). The numbers are **895
unreadable modifier lines** (down from 1,391 at the start, down from 994 at the first re-measure).

Failure mode, from `modLib.parseMod` on every line (the build excludes all of these either way,
because every path drops a line with a non-empty extra):

- 671 lines (562 unique) don't parse at all (`parseMod` returns nil) — the form isn't covered.
- 124 lines (83 unique) match a form but have no stat-map entry (`{}` + extra) — these are all mechanics
  the engine doesn't model: Slow Potency/Magnitude, Glory generation, Volatility, Combo on Hit,
  Chance-based Fork/Maim/Impale, Reflected Damage semantics, splash damage, crafting/fishing/gold.
- 100 lines (83 unique) parse but for a wrong shape (`list` is non-empty with an extra), e.g.
  "Removes 15% of Life Recovered from Mana when used" → `FlaskRecovery BASE -15`, and
  "250% of Melee Physical Damage taken reflected to Attacker" → `PhysicalDamage BASE 250`.
  These are correctly excluded by the build (any modList with an extra is dropped; the tooltip
  marks them unsupported), so no wrong number is shown — the garbage parse is inert. They are
  still listed as unreadable in the census, which is the honest call.

Ranked by impact across the evaluated batch (`--rank`), top of the list:

| Score | Seen in builds | Strong options | Group | Line |
|---:|---:|---:|---|---|
| 130.0 | 22 | 55 | Other | (10-15)% reduced Slowing Potency of Debuffs on You |
| 62.5 | 16 | 14 | Other | Offerings cannot be damaged if they have been created Recently |
| 56.2 | 0 | 56 | Movement, sprint, dodge roll | Your speed is Unaffected by Slows while Sprinting |
| 48.5 | 0 | 48 | Other | 20% chance for Damage of Enemies Hitting you to be Unlucky |
| 45.5 | 0 | 45 | Other | 40% increased Projectile Damage with Spears while there are no Enemies within 3m |
| 44.1 | 0 | 44 | Other | (20-30)% increased Rarity of Items Dropped by Enemies killed with a Critical Hit |

The top cluster — Slowing Potency of Debuffs on You (22 seen, 55 strong options, score 130) —
needs a player-side slow model: the engine has no "Slows on you" mechanic (it has enemy-side
slow via negative action/movement speed only). Closing it means adding the mechanic, not the parser.
**(UPDATE 2026-12-04: CLOSED — player-side slow model implemented, commit `784d93272`; see "Closed:
player-side slow model" section below. Offering timing (62.5) investigated → DEAD END, no consumer
(§3). Sprinting (56.2) already closed Nov 2026 (ModParser:3410) and the new slow model honours that
flag. **UPDATE 2026-12-04 (window 7): spear-no-enemies-nearby (45.5) CLOSED — "40% increased
Projectile Damage with Spears while there are no Enemies within 3m" now parses to a
Hit+Projectile+Spear Damage INC gated on a `NoNearbyEnemies` condition tag set by a
"Are there no Enemies within 3 m?" check option (the distance is decorative; one flag covers
all distances, matching the `OnlyOneNearbyEnemy` precedent). The line was previously a
wrong-shape cache entry (Damage INC 40 + discarded extra); the stale `ModCache` literal was
removed surgically (ModCache precedes ModParser). Unlucky-hit-on-you (48.5) → NO ENGINE
CHANNEL: the engine's luck machinery is offence-side (LuckyHits/CritLucky/LuckyHitsChance in
CalcOffence) plus chance flags on defence (block/dodge/suppression/EnemyUnluckyCrit); there is
no enemy-damage luck roll — enemy damage enters the EHP calc as an average
(`enemyDamageType` config), so "Damage of Enemies Hitting you to be Unlucky" has nothing to
attach to; report-only. Crit-kill item rarity (44.1) stays a dead end (no loot model).**
Same for the neighbourhood: Combo on Hit, Maim, Impale, splash damage, Volatility, Glory generation,
Reflected Damage, splash, and the crafting/fishing/gold lines (all non-calculation
mechanics).

Notable individually:
- "Offerings cannot be damaged if they have been created Recently" (16 seen): the engine has no offering-timing model (see the Minions phase: Offering damage/revival timing is explicitly not modelled).
- "Your speed is Unaffected by Slows while Sprinting" (56 strong): no Sprinting model (only movement-speed modifiers).
- The 10-line "Removes N% of Life/Mana Recovered from X when used" family (5 Life-flask + 5 Mana-flask lines) — a real flask-semantics gap: the engine's flask model applies one `recoveryMod` to the flask's total recovery and has no per-type conditional or conversion mechanic ("Life Costs Mana" / "Mana Costs Life"), so the 15% stays unsupported. (Counted in "Recovery, leech, regeneration", not in the Flasks group.)
- The 100 "garbage parse" lines are hygiene, not a calculation error — but the census counts them, so the effective progress is slightly lower than the raw line count suggests.

None of these are closeable as unconditional parser patterns; the next honest step is the
player-side slow model (slowing on you) **(done 2026-12-04)** or the Offering damage-timing model,
both of which need a mechanic, not a pattern. Census: 994 → 931.

A second verification pass, line by line (2026-11, modes from the same headless census tool),
makes the triage concrete. The three non-NIL buckets are not parser bugs:

- 83 unique "garbage parse" lines (`list` non-empty, `extra` non-empty) — e.g.
  "25% increased Pin duration" parses to `Duration INC 25` with the trailing " Pin ". The
  mod shape is wrong for the line: generic `Duration` is the skill's own duration, so applying
  it would move the wrong number. The game's own `ModCache.lua` stores these exact lines with
  the same shape (`c["10% increased Pin duration"]={{...name="Duration",type="INC",value=10}}," Pin  "}`) —
  the game drops these too, which is why they ended up in the gap inventory in the first place.
  The correct closures need per-context mods the engine doesn't read (`EnemyPinDuration` does
  not exist — the engine models only Bleed/Poison/Ignite/Chill/Freeze/Shock), so every such
  line stays unsupported. Same for "N% reduced Armour Break taken" (mod extracted was
  `Armour INC -25` — the wrong stat) and "Projectiles have N% chance to Pierce Enemies within
  3m distance of you" (mod extracted was `ProjectileCount BASE 50` — also the wrong stat;
  the game text implies a chance-based pierce at a distance, which has no mechanic).
- 83 unique "form match, no stat entry" lines (`{}` + extra) — Slowing Potency (the top
  cluster), Glory generation, Volatility, Combo on Hit, Puppet Master, Daze/Hinder/Blind
  magnitude, Dodge Roll distance, Fork chance, Maim on Hit, and all the crafting/fishing/gold
  lines. Each one simply doesn't exist as an engine mechanic.
- 671 NIL lines (562 unique) — forms the parser's grammar doesn't cover at all.

Only the 100 garbage-parse lines are candidates for a parser-level fix, and none of them are
safely fixable with an extra-strip: stripping the trailing text would apply a
context-independent mod (skill duration, armour, generic damage, generic projectile count),
which is wrong. A real fix for each needs a context-aware mod shape (`EnemyAilmentDuration`
doesn't exist for pin/daze/blind/hinder; `EnemyFreezeDuration` exists but these lines aren't
for Freeze) — i.e. a new mechanic plus a parser pattern, not a pattern alone. That is a
mechanics-phase job, not a census-tooling job.

### Closed: the Unique "Increases Movement Speed by 25% ..." lines (November 2026)

The unique `UniqueSetMovementVelocityPerEvasion1` (variant 1 `[500,500]`, variant 2
`[800,800]`, variant 3 bare — all with the same base line, `src/Data/ModItemExclusive.lua:1997`)
reads:
"Increases Movement Speed by 25%, plus 1% per N Evasion Rating, up to a maximum of 75%".
The line never parsed (NIL): the engine's movement-speed tag pattern required
"1% increased Movement Speed per N ..." and the "up to a maximum of" tail was not
consumed. Fixed with ONE `specialModList` entry in `src/Modules/ModParser.lua`
(function receives `tonumber(cap[1])` as `base` first, then `unpack(cap)` — same
convention as every other special entry), producing `MovementSpeed INC 1` with a
`PerStat{Evasion, div=N, limit=75, limitTotal=true, base=25}` tag — matching the
supported "1% increased Movement Speed per N Evasion Rating, up to 75%" shape
exactly, plus the base 25% the original line always had. Entries for the 500/600/800
variants added to `src/Data/ModCache.lua` (the pre-generated cache the headless
wrapper loads). The shapes were copied from the fresh parser's own output (probed headless) and verified to match it field-for-field.

Census: 941 → 938 (the 3 standalone variants closed). The three combined lines that
carry the second clause "Other Modifiers to Movement Speed except for Sprinting do not
apply" (unique lines 720–722) plus the standalone rune line carrying the same clause
(line 558), and the two "Your speed is Unaffected by Slows while Sprinting" lines
(rune and unique), remain unreadable — there is no Sprint model (only movement-speed
modifiers), so those clauses stay excluded by the build either way and are not
parser-closable. The rest of the group (the Dodge-Roll distance / speed-penalty
modifiers and the Tamed Beasts ascendancy) is the same story — dodge-roll / beast
mechanics, not movement-speed modifiers — so those lines are blocked the same way.

### Closed: the Cold/Fire Movement Speed Penalty and the Parry-Hit Area of Effect lines (November 2026)

Two more clusters closed with one anchored `specialModList` entry each (both in
`src/Modules/ModParser.lua`, next to the existing
`"(%d+)%% reduced movement speed penalty while actively blocking"` entry), plus surgical
hand-written `src/Data/ModCache.lua` literals for the same lines:

- "5% reduced Movement Speed Penalty from using Cold Skills while moving" and
  "5% reduced Movement Speed Penalty from using Fire Skills while moving" (`ModParser`
  produces `MovementSpeedPenalty INC -5` with a
  `SkillType{skillTypeList={29}}` / `{28}` tag — same mod shape the engine already
  consumes — `-5` because the pattern is INC semantics for a 5%-less penalty; note
  `ModParser`'s generic form does NOT cover it: `"using Cold Skills"` breaks the
  generic `... using skills while moving` pattern, so the entry is anchored). Cache
  entries written field-for-field from the fresh parser's probe output, same as the
  movement-speed variants above.
- "15%/20%/8% increased Parry Hit Area of Effect" (`ModParser` produces
  `AreaOfEffect INC 15/20/8` with a `SkillName=Parry`, `includeTransfigured=true`
  tag — exactly the shape the generic form produced, with the stray "Hit" tail
  absorbed by the pattern). Cache entries hand-written the same way. The word "Hit"
  was simply not matched by the generic path (skill-name scan leaves " hit area of
  effect"), so the anchor is the honest fix, not an extra-strip: stripping the
  leftover "Hit" would produce the same mod with the line silently read as unreadable.

Census: 938 → 931 rows (8 unique lines closed in total across this batch and the
previous pass). Buckets (all rows): GARBAGE 118 → 111 (91 unique, down from 96
unique); EMPTY_WITH_EXTRA 145 unchanged; NIL 675 unchanged. The three combined
movement-speed variants and the Sprint-clause lines remain unreadable
(see the section above).

### Closed: the banner-tailwind cluster (November 2026)

Three anchored clusters closed (plus one stale cache literal corrected) with one anchored
`specialModList` entry each (in `src/Modules/ModParser.lua`, next to the "placed banners also grant
... increased attack damage" entry) plus surgical
hand-written `src/Data/ModCache.lua` literals copied field-for-field from the fresh parser's own probe
output (no patterns invented; shapes verified against the fresh `dofile("Modules/ModParser.lua")` probe,
not assumed):

- "Banners also grant 2% of Life Regenerated per second to affected targets" and
  "Banners also grant +25% to all Elemental Resistances affected targets" — `ModParser` produces an
  `ExtraAuraEffect LIST` (inner `LifeRegenPercent BASE 2` / `ElementalResist BASE 25`) carrying the
  `Condition:BannerPlanted` tag and the `SkillType:Banner` tag — the same nested shape the generic
  banner prefix path produced, but with the condition tag the entry passes through. Cache literals
  written field-for-field from the fresh parser's output.
- "Gain Tailwind on Critical Hit, no more than once per second" — `ModParser` produces the existing
  `Condition:CanHaveTailwind` FLAG with `Condition:CriticalStrike` tag, exactly the shape the generic
  `"Gain Tailwind..."` path already produced, except the cache literal had a stale extra tail
  (", no more than once per second ") that blocked it. The literal's tail was corrected to nil — the
  once-per-second throttle is deliberately not modelled (there is no tailwind-throttle mechanic in the
  engine), so the literal must be nil-extra, and the line parses clean through the cache.
- "50% of your Base Life Regeneration is granted to Allies in your Presence" (4 identical rows in
  the gap tally) — a fourth anchored entry
  (`(%d+)%% of your base life regeneration is granted to allies in your presence`) producing the same
  shape the generic `allies in your presence` prefix path produces: an `ExtraAura` LIST with
  `onlyAllies = true` and inner `LifeRegen BASE 50`. Cache literal corrected (nil tail)
  field-for-field from the fresh parser's output. The four combined variants sharing the
  "granted to Allies in your Presence" clause ("... +10 to all Attributes" / "+30 to Dexterity" /
  "+30 to Intelligence" / "+30 to Strength") are not in the gap tally (they never occur as item or
  passive affix text in the game data) — they are stale cache entries only, so nothing further is
  owed for them.

Note: the fresh parser matches these with the **whole line as the pattern** (no `( ... )?` group — quantified
groups silently fail in this runtime's pattern matcher), so the whole line is consumed by the pattern
and the leftover cannot reach the extras pane. The banner and allies patterns, plus the generic
re-anchor path (`specialModList["^"..k.."$"]`), are exercised; `modLib.parseMod` round-trips every
line clean (`extra` nil).

The remaining Tailwind-adjacent lines stay unreadable,
blocked on mechanics rather than patterns:

- "Lose all Tailwind when Hit" (2 rows, 1 unique — line 174 and 691): the build's own ModCache stores
  `{nil,"Lose all Tailwind when Hit "}` — no flag handler exists in the engine for "lose tailwind on hit",
  so the line stays excluded. (Pairs with the now-closed "Gain Tailwind" line, but is a distinct mechanic.)
- "Banners gain 5 Glory per second" / "There is no Limit on the number of Banners you can place" /
  "+1 to maximum number of placed Banners" / "Banners always have maximum Valour" — no Glory mechanic, no
  banner-placement counter or "always max valour" config in the engine (CalcPerform's banner branch sums
  `MaximumValour`/`Multiplier:ValourStacks` fresh; `modDB:Flag(nil,"Condition:BannerPlanted")` is read,
  but "always maximum valour" is not consumed by any parser path).

### Closed: the onslaught-on-hit cluster (November 2026)

Four anchored `specialModList` entries (in `src/Modules/ModParser.lua`, next to the banner/allies
entries) closed four unreadable lines — each previously parsed to a mod with a stray tail ("when Hit",
"ing Blow", "ting your Marked targets") — plus one stale ModCache literal corrected:

- "Gain Onslaught for 3 seconds when Hit" and "You gain Onslaught for 6 seconds when Hit" — one
  pattern family (`gain onslaught for (%d+) seconds when hit` / `you gain onslaught for (%d+) seconds when
  hit`), both producing `flag("Condition:Onslaught", nil, ModFlag.Hit)` — the same shape the cached
  "gain Onslaught for 10 seconds on kill" / "on Hit" lines produce (`Condition:Onslaught` FLAG, `flags=4`).
  The duration is deliberately not modelled (there is no on-hit-duration mechanic in the engine —
  `flag()` is a boolean), consistent with the existing on-hit-onslaught lines.
- "Companions gain Onslaught for 4 seconds on Hitting your Marked targets" — produces a `MinionModifier LIST`
  (tag `SkillType:CreatesCompanion` = 219) wrapping a `Condition:Onslaught` flag, the inner mod carrying
  `flags=ModFlag.Hit` and an `ActorCondition` tag (`enemy`, var `Marked`) — the target filter the line
  requires (mirrors the shape the "Companions deal N% increased damage to your Marked targets" line
  produces). The "4 seconds" duration is not modelled, as with the player-side lines.
- "50% chance to gain Onslaught on Killing Blow with Axes" — `flag("Condition:Onslaught", nil,
  bor(ModFlag.Hit, ModFlag.Axe), 0, { type = "Condition", var = "KilledRecently" })` — `flags=65540`
  (Axe|Hit), the same shape the fresh parser already produced before the fix; only the stray tail
  (" ing Blow ") is gone. The stale cache literal was corrected to the same shape with nil extra (verified
  field-for-field).

All four lines now parse clean via `modLib.parseMod` and the fresh `dofile("Modules/ModParser.lua")`
probe, with nil extra. The reference import build re-runs with zero numeric movement (Combined DPS
153,158,304; Survivability 18,825; Recovery 266.4/s; spirit -54; Life 2365 — identical to before the fix).
None of the four lines occur in the recorded reference profile, so the fix cannot have moved its numbers
— the report is honest, not merely unaffected.

Not closed but honestly reported:

- "Gain Onslaught for 4 seconds when your Marks Activate" (1 unique, nil-bucket): no parser entry
  consumes the "Marks Activate" trigger (no parser pattern, no Marks-consumption in `CalcPerform` — only
  data-only references in `ModRunes`/`QueryMods`), so the line is mechanic-blocked, not a parser gap.
  (The sister line "Gain Onslaught for 10 seconds when you cast socketed golem skill" is already covered
  — `Condition:Onslaught` FLAG with the `SummonedGolemInPast10Sec` condition.)
- "15% chance to gain Onslaught for 3 seconds when you kill an enemy affected by Abyssal Wasting"
  and the (10-20)% range form of the same line (both in the gap tally): these need an enemy-condition
  filter for "affected by Abyssal Wasting" (no `ActorCondition` shape exists for it; the existing cached
  literal drops the filter entirely) and, for the range form, a range/base parse that does not exist.
  Neither is invented; the range form parses to nil (NIL bucket).
- "100% chance to Daze Enemies whose Hits you Block with a raised Shield" — the trigger is the specific
  block (not the enemy's hittability) and the target filter (the enemy whose hit was blocked) has no
  engine path — no `DazeChance`-on-block condition and no target-scoped daze mechanic. Stale cache
  literal produces a bare `DazeChance BASE 100` with the stray tail — mechanic-blocked; not invented.

Census: 931 → 924 → 920 → 895 rows (742 → 738 → 728 unique). Buckets (all rows): GARBAGE 104 → 100
(87 → 83 unique); EMPTY_WITH_EXTRA 145 → 124 (89 → 83 unique); NIL 675 → 671 (566 → 562 unique).

### Closed: the glory-generation cluster (November 2026)

Three anchored `specialModList` entries (in `src/Modules/ModParser.lua`, alongside the banner/onslaught
entries) closed the glory-generation lines, plus one consumption hook in the Glory-uptime calc:

- "(N)% increased Glory generation" (plain) — `mod("GloryGeneration", "INC", N)`. Closed by the
  anchor `^(%d+)%% increased glory generation$`. Covers the notable 15% (1 line), the passive 15%/20%/8%/
  50% variants (the rune line "50% increased Glory generation"), and the range forms — the tally
  resolves ranges to their maximum with `itemLib.applyRange(line, 1)`, so "(10-20)% ..." reads as
  "20% increased Glory generation" and the plain anchor consumes it. (The range lines were affirmed by
  the anchored plain entry, not by a range-aware pattern — no range-aware pattern was invented.)
- "(N)% increased Glory generation for Banner Skills" — `mod("GloryGeneration", "INC", N)` with
  `{ type = "SkillType", skillType = SkillType.Banner }` (89) — only applies when the Glory-generating
  skill is a Banner Skill. Closed for the 18%/20% variants (the "(15-20)% ... for Banner Skills"
  range form reads through the same applyRange → 20% path).
- "Body Armour grants (N)% increased Glory generation" (ascendancy body-armour affix) — `mod(
  "GloryGeneration", "INC", N)` with `{ type = "ItemCondition", itemSlot = "Body Armour", rarityCond =
  "NORMAL" }` — the same tag shape the engine already consumes elsewhere for body-armour affixes.

The mods are now actually consumed, not just parsed: `gloryUptime` (in `src/Modules/CalcTriggers.lua`,
used by `calcs.chayulaGlory` for the Archon buff's uptime) sums `GloryGeneration` INC — plain mods
always, banner-tagged mods only when the Glory-generating skill is a Banner Skill (`isBannerSkill =
parent.skillTypes and parent.skillTypes[SkillType.Banner]`; the non-banner branch uses `Sum("INC", nil,
"GloryGeneration")`, which — because tagged mods are rejected by `EvalMod`'s skill-type filter when no
cfg is passed — does not double-count the banner variant). The reference import build re-runs with zero
numeric movement (Combined DPS 153,158,304; Survivability 18,825; Recovery 266.4/s; spirit -54; Life
2365 — identical to before the fix); none of the closed lines occur in it, so the numbers are honestly
unaffected, not merely unaffected. Six hand-updated `src/Data/ModCache.lua` literals corrected stale
entries to match the fresh parser's output field-for-field (15% plain, 20% plain, 8% plain, 50%
plain, 18%/20% banner, 60% body-armour) — none of the tally's glory rows carried a cache entry before
this pass (except the stale ones), and the tally would have shown them as "form match, no stat entry".

Not closed, honestly reported:

- "Allies in your Presence have 30% increased Glory generation" (1 line): the only remaining
  line-shape in this cluster. The engine's ExtraAura path (via `onlyAllies`) stores the inner mod as
  a buff export; it is never read by the Glory-generation calc — a mod added here would be silently
  unread. Closing it needs an ally-scoped Glory-generation consumption path in `gloryUptime`
  (ExtraAura → allies' Glory generation), which the engine does not model. Blocked on the mechanic,
  not the parser; left unreadable.
- "Skills which require Glory generate (2-5) Glory every 2 seconds", "(60-75)% chance for Skills to
  retain 40% of Glory on use", "When a Banner expires, recover 15% of the Glory required for that
  Banner", "Banners gain 5 Glory per second", "A random Skill that requires Glory generates 50% of its
  maximum Glory when your Marks Activate", "Skills gain 1 Glory every 2 seconds for each Rare or Unique
  monster in your Presence", "Skills have a 15% chance to not consume Glory", "Recover 1% of maximum
  Life per Glory consumed" — all real Glory-generation mechanics the engine doesn't model
  (per-second generation, retention on use, expiry recovery, marks-activation, presence/chance).
  Not parser-closable; each needs its own mechanic, which is the honest position.
- The "(10-20)%/(50-85)% increased Glory generation" range forms are kept honest by the tally's own
  applyRange convention — a sourced-from-maximum reading, identical to the default-quality behavior
  of every other ranged modifier in this inventory. No range-aware parser was invented; a line
  whose range matters would still need the right range-aware entry.



### Closed: the spirit-reservation negative form and slows-while-sprinting lines (November 2026)

Two small anchored `specialModList` entries closed two lines that the generic parser could not read
honestly — both verified against fresh parser output field-for-field and written as hand-updated
`src/Data/ModCache.lua` literals.

- "-20% increased Spirit Reservation Efficiency" (the only line in the data using the negative-increased
  form, a notable/keystone node — tree 37778 "Self Sacrificing"): the generic `^(%d+)% reduced` /
  `^(%d+)% increased` forms can't read the leading `-`, and the `BASE` fallback would emit
  `SpiritReservationEfficiency BASE -20`, which the engine consumes as a flat −20 amount (the wrong shape —
  "reduced" is `INC -20`). Closed by the anchor `^%-(%d+)% increased spirit reservation efficiency$` in
  `specialModList`, producing `SpiritReservationEfficiency INC -20` — the same shape "reduced Spirit
  Reservation Efficiency" produces (verified: the fresh parser's output, and the stale cache literal
  `c["-20% increased Spirit Reservation Efficiency"]` was rewritten from the garbage shape to the
  verified shape). The wrapped combined line that only existed to show the stale garbage shape
  ("-20% increased Spirit Reservation Efficiency 40% increased Reservation Efficiency of Minion Skills")
  is no longer produced — line 1 parses cleanly now, so the tree never joins the two lines. Census:
  895 → 892 rows (Spirit, reservation, auras, Presence 34 → 33).
- "Your speed is Unaffected by Slows while Sprinting" (rune + unique): the generic parser has the
  unconditional form ("your speed is unaffected by slows" → `UnaffectedBySlows` FLAG) but nothing for
  the sprinting variant, which the generic `while sprinting` tag would not have attached to a flag.
  Closed by the anchor `^your speed is unaffected by slows while sprinting$` in `specialModList`,
  producing `UnaffectedBySlows FLAG true` with `{ type = "Condition", var = "Sprinting" }` — the same
  shape the engine already consumes for "cannot be heavy stunned while sprinting". The conditional flag
  is evaluated against the build's sprint state by `modDB:Flag(nil, "UnaffectedBySlows")` (in
  `CalcPerform.actionSpeedMod` and the enemy-Slowed check), which is honest: the modifier applies only
  while sprinting. The stale cache literal `c["Your speed is Unaffected by Slows while Sprinting"]` was
  rewritten from the nil shape to the verified shape. Census: 895 → 892 rows (Movement, sprint, dodge roll
  20 → 18).

Not closed (honestly reported): the combined line
"Your speed is Unaffected by Slows while Sprinting 10% less Movement and Skill Speed per Dodge Roll in the
past 20 seconds" — the wrapped variant of the two lines above plus the dodge-roll modifier. The dodge-roll
modifier ("per Dodge Roll in the past 20 seconds") has no engine path (a per-dodge-roll cooldown
multiplier), so the combined line stays unreadable — its stale cache literal remains a nil-extra.

Both lines feed mods/flags the engine already sums — no new consumption was added. The sprinting flag
adds the missing conditional path: with no sprinting condition the modifier does nothing, which is the
honest behavior (the modifier only applies while sprinting). Neither line occurs in the recorded reference
import build (tree node 37778, the sprinting-slows unique and the sprinting-slows rune are absent from it),
so a re-run would be honestly unaffected; the reference build was not re-run for this pair.

For each mechanic:
- Write the rule down with its source (patch note, help text or wiki test), in a comment next to
  the code.
- Add a configuration option where the state isn't known (e.g. "Archon is active").
- Add a spec with a hand-calculated result.

### Closed: player-side slow model — "reduced Slowing Potency of Debuffs on You" (December 2026)

The top-ranked open cluster (score 130, 22 builds, 55 strong options) — "(10-15)% reduced Slowing
Potency of Debuffs on You" — is now modelled. The engine had enemy-side slow only (negative
ActionSpeed/MovementSpeed) plus the `UnaffectedBySlows` flag; there was no player-side slow source
and no potency scalar.

- **Parser**: anchored `specialModList` pattern `^(%d+)%% reduced slowing potency of debuffs on you$`
  → `SlowPotency INC -num` (ModParser.lua).
- **Config source**: count option `slowedOnYouEffect` ("Slowed by (%)") in ConfigOptions.lua →
  `SlowOnYou BASE` on the player modList (m_max-guarded).
- **Consumption**: `CalcPerform.actionSpeedMod` subtracts `SlowOnYou × (1 + SlowPotency/100)` from
  the action-speed sum (non-`UnaffectedBySlows` branch); `CalcDefence.MovementSpeedMod` subtracts the
  same potency-scaled value from the movement-speed INC pool. Both honour `UnaffectedBySlows`.
- **ModCache precedence (the gotcha)**: `Main.lua` loads the pre-generated `src/Data/ModCache.lua`
  at boot and its entries **take precedence over the parser** — a new pattern is dead code while a
  stale cache literal for the line exists (the 12 affix lines were cached `{nil, extra}` =
  unparseable). Fixed by deleting the 12 stale empty entries (`X% reduced Slowing Potency of Debuffs
  on You` at 4/5/8/10/12/15/16/20/24/25/45/50%); parseMod regenerates them at runtime. Multi-mod
  wrapped lines (which carry real parsed mods) were deliberately left untouched. Full regeneration
  exists via `REGENERATE_MOD_CACHE=1` (Main.lua:123-130) but rewrites the whole 1.6 MB file; the
  surgical deletion was preferred.
- **Spec**: `spec/System/TestSlowOnYou_spec.lua` — 4 tests: inert at default; 30% slow → 0.7
  action+movement; 30% slow + 25% reduced potency → 0.775; `UnaffectedBySlows` → 1.0. Suite:
  200/0/0 across 8 specs; reload-check FAILURES 0 (no reference build carries the affix; dumps
  bit-identical).
- **Census**: unchanged (423 active / 303 support) — this is an engine mechanic, not a
  SkillStatMap wiring; the affix lines were never gem stats.

- **Sprint interaction (verified 2026-12-04)**: "Your speed is unaffected by slows while Sprinting"
  (ModParser:3410, closed November 2026) sets `UnaffectedBySlows` under a `Sprinting` condition tag.
  This model is safe against it — the slow subtraction sits in the `else` of the existing
  `UnaffectedBySlows` check in both `actionSpeedMod` and `MovementSpeedMod`, and
  `ModDB:FlagInternal` honours condition-tagged flags via `context:EvalMod`, so a sprinting build
  skips the new code. No change was needed.

Next cluster — "Offerings cannot be damaged if they have been created Recently" (62.5) — was
investigated 2026-12-04 and is a **DEAD END (no consumer)**; see the §3 item below. Do not re-explore.

### Status (November 2026, ground surfaces — shocked + ignited)

The three ground-surface unique lines are now readable and the item-panel honest. Two of the three needed no new parser work (the anchored
patterns were already in `specialModList`); what was missing was the cached literal shape and the
statOrder tag — the parser entry was already there for the shocked line, the fresh literal was
missing:

- **UniqueShockedGroundWhileMoving1** (boots): statOrder mis-tag `{ 3981 }` → `{ 4005 }`. Text matches
  `stat_descriptions.lua` [4005] exactly — `unique_boots_secondary_ground_shock_while_moving` (the
  item-panel previously showed the crossbow wound-added-fire description for the unique). The anchored
  parser pattern `"drop shocked ground while moving, lasting (%d+) seconds"` was already in
  `specialModList` (line 4219, mirroring the "drops" variant) — `ShockBase BASE` equal to
  `BaseShockMagnitude` with `{ type = "ActorCondition", actor = "enemy", var = "OnShockedGround" }` —
  serving `modLib.parseMod` returns list = 1, extra = nil, mod `ShockBase` BASE 20. What was broken was
  the cached ModCache literal (stale `{nil, line}` kept by the dispatcher), now replaced with the
  fresh parse shape (verified in the plan's Status section below).
- **UniqueBurningGroundWhileMovingMaximumLife1** (boots — ignited variant): statOrder mis-tag `{ 3980 }` →
  `{ 4004 }` (stat_descriptions [4004], `unique_boots_secondary_ground_ignite_while_moving_base_fire_damage_%_of_life`). Fresh literal
  at ModCache (line 7181), unchanged in shape (`GroundIgniteBaseDamage` MAX 1, `PercentStat` Life 10%,
  verified against the fresh parse).
- **UniqueCharmIgniteEnemiesInPresence1** (charm — ignited variant): statOrder mis-tag `{ 5616 }` →
  `{ 5640 }` (stat_descriptions [5640], `charm_ignite_ground_as_though_dealing_fire_damage_equal_to_x%_of_your_maximum_life_when_used`,
  text identical to the unique's). The line now has the anchored parser pattern just added to
  `specialModList` (`"creates ignited ground for 4 seconds when used, igniting enemies as though dealing
  fire damage equal to (%d+)%% of your maximum life"`, mirroring the boots unique's pattern and giving
  the same `GroundIgniteBaseDamage` MAX 1 + `PercentStat`-Life shape — `ModParser.lua` line 2622),
  giving a fresh literal at ModCache (line 6978; verified: list = 1, extra = nil,
  `GroundIgniteBaseDamage` MAX 1, `PercentStat` Life 500%).

The charm's mod now feeds the same Presence/Ground Ignite consumption in `CalcOffence` (the `Ground
Ignite DPS` row, base × `IgnitePercentBase` × `Ignite Magnitude` × effective DPS, per enemy on the
ground, not in CombinedDPS) — same mechanic, same ponytail (per-enemy, not on this skill's ignite). The
shocked unique IS consumed — its mod is read through `CalcPerform.lua`'s ailment block: `ShockBase`
→ `ModStore:Tabulate("BASE", ..., "ShockBase")` → `ShockOverride` `BASE` (tags carried through `unpack(mod)`)
→ `output["CurrentShock"]` and `output["MaximumShock"]` (the `Current Shock` / `Maximum Shock` display rows),
gated on the enemy-side `ActorCondition` `OnShockedGround` (the *Is the enemy on Shocked Ground?*
config option) — byte-identical to the "drops shocked ground" lines, which run the same path. The charm's combined
literal (`25% Chance to gain a Charge when you kill an enemy Creates Ignited Ground ...`, mixed
mechanic) is deliberately untouched. Census: 892 rows / 726 unique lines at the end of the last
pass → 891 rows / 725 unique lines after this close; the shocked-ground and charm lines are gone from
`gaps.tsv` (Ailments 58 → 57; charm-adjacent Ground surfaces unchanged at 11 — the 11 existing rows are
other ground-surface lines). Neither line occurs in the recorded reference import build, so a reference
re-run would not display them; no reference re-run was made.

### Status (November 2026, ground surfaces — 11 remaining rows verified blocked)

The 11 remaining `Ground surfaces` rows were re-traced end to end; none can be closed honestly without
genuinely new engine mechanics, so they stay fenced:

- **Soaring Ground** (ascendancy line; `Soaring*` bases in `helmet.lua`/`shield.lua`/`spear.lua`,
  `NightfallSoaringMidnightPlayer` gem): needs the Soaring Ground trail mechanic. No engine code,
  no display row.
- **Jagged Ground** (`#% increased Jagged Ground Duration` / `Enemies in Jagged Ground you create take
  #% increased Damage`; `SupportJaggedGroundPlayer` / `-Two` support gems, `Earthquake`-family
  skills): needs the Jagged Ground mechanic (duration, ground damage, Aftershock, charges).
  `#% increased Magnitude of Jagged Ground you create` parses (`EnemyJaggedGroundMagnitude INC`)
  but has no consumer; `#% increased Jagged Ground Duration` parses only to a generic `Duration INC`
  with extra text and is correctly fenced — no consumer exists, so an apply would misapply it to
  skill duration.
- **Wind Skills boosted by Elemental Ground Surfaces** (unique lines × 5; `UniqueWindSkillsBoostedBy*
  Ground1`, `UniqueLoreweaveTheTamingElementalGroundBoost1`, statOrders 10551/10552): needs the
  Elemental Ground Surfaces mechanic. No consumer for `WindSkillsBoostedBy*Ground`; the lines parse
  only as nil-extra.
- **Tailwind** (`Gain Tailwind on Critical Hit, no more than once per second`; `Lose all Tailwind
  when Hit` ×2; ascendancy ×1): `Gain Tailwind on Skill use` / `Gain ... Critical Hit` parse to
  `Condition:CanHaveTailwind FLAG` (the *# of Tailwind Stacks* config appears and the user picks the
  count — the honest existing model, no on-crit throttle). `Lose all Tailwind when Hit` is
  unreadable (nil-extra; `ModScalability` confirms it is unsupported). Honest option: keep the
  manual-stack model rather than invent an on-crit trigger.

All four groups stay fenced as mechanic-blocked in this pass.

One process note worth keeping on record: a `REGENERATE_MOD_CACHE=1` probe run had regenerated
`ModCache.lua` from the item-DBs only, silently dropping 10 hand-written stale literals that no live
data line produces (8 stale nil-extra combined lines — the negative-spirit minion-skills line, five
`50% of your Base Life Regeneration...` variants, the two `Increases Movement Speed...`
other-modifiers-except-sprinting variants, the `Your speed is Unaffected by Slows...` dodge-roll
variant — plus two standalone `Grants Skill: Elemental Expression` / `Grants Skill: Elemental Storm`
lines the tree nodes reference). The file was reverted to HEAD and the 21 session literal updates
(fresh parse output, verified) re-applied key-matched; restored lines kept verbatim, and a full
probe sweep confirms the restored shapes. Stale-literal preservation remains the rule for every
further probe pass — fresh-parse verification, never a regeneration, is the discipline.

### Status (November 2026, top-cluster verification)

The spirit-reservation negative form and slows-while-sprinting lines (above) were re-verified intact at
the start of this pass: both parse clean — `-20% increased Spirit Reservation Efficiency` →
`SpiritReservationEfficiency INC -20`, `Your speed is Unaffected by Slows while Sprinting` →
`UnaffectedBySlows FLAG true` with the `{ type = "Condition", var = "Sprinting" }` tag — both with nil
extra (fresh `modLib.parseMod` probe; the cached literals unchanged).

The remaining top-ranked clusters were re-checked against the data, the parser, and the engine. All are
mechanic-blocked: none of them can be closed honestly without a new consumption path, and the data-side
substitutions that would "fix" them would produce a mod the engine consumes as the wrong shape or as
nothing at all.

- **Slowing potency** (46 lines — the single largest cluster, ~395.0 in the census rank): data entries
  tag `statOrder = { 4746 }`, which is the wrong stat — `[4746] = "{0}% increased Mana Cost Efficiency
  while on Low Mana"`. The correct stat is `[4770] base_slow_potency_+%` (`{0}% reduced Slowing Potency
  of Debuffs on You`, and the negate form `{0}% increased Slowing Potency of Debuffs on You`). The
  engine consumes no slowing-potency mechanic at all (`grep -i slow_potency` across `src/` finds the
  stat description, the corrupted upgrade line, the niche `Data/Misc.lua` per-player value, and nothing
  in a consumption path), so the mis-tag cannot be closed by a parser entry. **Fixed (November 2026):**
  the `statOrder` mis-tag was corrected to `4770` in all 15 data entries (`ModCorrupted`, `ModItem`,
  `ModItemExclusive`, `ModJewel`, `ModRunes`, `ModVeiled`). The item-panel summary is now honest, but the
  modifier is still inert — closing it needs a player-side slow model in `CalcDefence`/`CalcOffence`,
  which is Phase 3 engine work, not a parser entry.
- **250% / 1000% of Melee Physical Damage taken reflected to Attacker** (5 lines): same shape — data
  tags `statOrder = { 2241 }` (wrong; correct is `[2265] melee_physical_damage_taken_%_to_deal_to_attacker`).
  `grep -i reflected` in `Modules/Classes` finds no reflection mechanic; no parser path exists.
  Data bug + no engine path.
- **Remnant pickup radius** (23 lines): data tags `statOrder = { 9740 }` (wrong; correct is
  `[9764] remnant_pickup_range_+%`, with `gem_stat_descriptions.lua` also carrying an N%-further form).
  The engine's Remnant handling (`CalcOffence` line ~1660) models infusions/pull effects, not pickup
  radius. Data bug + no engine path.
- **Spears — no enemy within 3m** (rank ~132.5): `ModCache` line 4186 sets `flags=268436484`; the
  pattern requires "no enemies within 3m" — the engine has no enemy-distance condition of that form
  (`ConfigOptions` has `Multiplier:enemyDistance` and a 5-enemy-within-3m `Surrounded` condition, neither
  of which feeds a skill modifier). The spears-keyword flag is honest but the tail must stay nil.
- **Drop Shocked Ground while moving** (rank ~120) and **Offerings-recently-created** (rank ~150),
  **Unlucky damage** (rank ~148): no parser entries, no `CalcPerform` consumption ("on the head" family
  has a stray tail; the Unlucky family has no engine path), and the glory parser/consumption
  (`gloryUptime`, CalcTriggers) is for the banner-tagged banner skill, not "Allies in Presence have
  increased Glory generation".
- **Combo-on-Hit** (rank ~130): no combo-building mechanic anywhere in the engine.
- **DoT-if-started / not-started-in-past-second** (rank ~117.5 ×2), **Rarity-drop-crit-hit** (rank ~117),
  **Energy Shield recharge** (rank ~113), **DoT-cannot-bypass-ES** (rank ~114), **Allies-in-Presence
  glory** (rank ~117.5): each is unmodelled in `CalcOffence`/`CalcDefence`/`CalcPerform` — no flag, no
  conditional path, no stat to consume. Honestly closed nowhere.
- **Partial parses** (82 lines, all with a stray tail): the mod the parser emits is real in shape
  (e.g. `Damage INC 10` for "10% increased Damage to Immobilised Enemies", `Duration INC 25` for
  "25% increased Pin duration", `CritChance INC 10` for "10% increased Critical Hit Chance against
  Humanoids") — but the tail (an enemy condition, a duration concept, an "additional projectile"
  trigger, a window-of-time modifier) is mechanic-blocked, so the mod must not be consumed as-is:
  accepting it would fabricate a plain modifier the line never grants. Fixing the parser to emit
  something else would be worse. Dropping the tail (nil-extra) would be a lie, not a close.
- **Empty parses with a stray tail** (83 lines, e.g. "You have a Smoke Cloud around you while
  stationary", "Poison you inflict is Reflected to you", "Infinite Parry Range"): the engine has
  no consumption for these (no smoke-cloud trigger, no poison-reflection mechanic, no infinite-parry
  multiplier) and no parser entry exists; fencing them as nil-extra empty parses would move the census
  count without making them readable.

The census (892 rows / 726 unique, from `gaps.tsv`) still holds the spirit/sprinting closes
(Spirit/reservation 34 → 33; Movement/sprint/dodge roll 20 → 18) with every other family unchanged. No further clusters re-run in this pass. The honest
conclusion is that nothing in the top-ranked list is closable by parser entries this session — the
remaining work is engine/mechanics support (or a deliberate, documented decision to leave a family
blocked), which is the Phase 3/4 work the plan's later sections describe.

### Phase 4: Approximation model

Build this once Phase 3's state flags exist, because it supplies them with rates. See the next
section.

Progress:
- **Second pass** (November 2026, `calcs.perform` in `CalcPerform.lua`): estimates that need the main skill's rates, known only after
  its offence calculation, used to be report-only. Now the first pass marks that it has one (`output.ApproxFeedsSecondPass`); the
  environment is restored to a snapshot taken before the first pass (`calcs.snapshotEnv`: the environment, its actors, modifier
  databases, items and skills, one level deep, in place, so every caller and the optimizer get it), and a second pass feeds the
  first pass's estimates in before offence (`output.ApproxSecondPass`):
  - average Elemental Infusions → `Multiplier:<Element>Infusion` for counts left empty;
  - charges from hits, critical hits and uses → the charge count (charges per use for a consuming main skill), the charges consumed
    Recently → their multiplier; Nebuloch's crit share → crit chance, share × 100% + (1 − share) × the attack's own chance;
  - Archon sources with a known event rate wait for it after the recovery period: uptime = duration / (duration + recovery +
    1 / rate). Arbiter's Ignition (`gain_archon_elemental_when_you_ignite_enemy_chance_%`, now mapped) has rate = chance × the main
    skill's Ignites per second; "after spending 100% of your maximum mana" has rate = mana spent per second / maximum mana. Sources
    without a rate in PoB (Energy Shield Recharge, High Infernal Flame, Command skills, Offerings, Overgrown plants) keep the
    immediate assumption.
  - Configured values win, as before; the breakdowns of fed values say "from the first pass's rates, used in the second pass".
  - Ceiling: one extra pass, not a fixed point (the second pass's rates would move the estimates again). Cost: approximations off
    is one pass, bit-identical, without a snapshot; on, the snapshot costs about a fifth of a pass (3.4 ms against 2.8 ms per
    evaluation on the Lightning Arrow test build), and a build that needs the second pass takes about 1.6× (4.5 ms).
  - A first version re-initialised the environment with an accelerated `initEnv` instead; that drops what `initEnv` writes
    straight into the modifier database in the skipped steps (item Spirit, charm slots, The Adorned multipliers, group properties,
    Hollow Palm, node counts from the optimizer's added nodes). `calcFullDPS` used to reuse an environment between skills that
    way, so the Full DPS of the second and later skills of one weapon set missed those values (item Spirit, for one). Fixed:
    it takes a `calcs.snapshotEnv` of the environment before each skill and restores it before the next one of the same weapon
    set (paired weapon-set environments and a change of set still get a full `initEnv`). A snapshot restores once, hence one
    per skill; TestFullDPSCache checks every skill's Full DPS against its own main calculation, with item Spirit.
  - Still report-only: the infused share of casts (no infused skill variants), Ignite / Shock spread pack values (by design).

### Phase 5: Exporter extensions (as needed)

When a mechanic needs a value that isn't exported (buff durations and limits, monster scaling,
infusion numbers):
- find the table with dat-schema or poe-dat-viewer,
- add it to `src/Export/spec.lua` and an export script, and
- regenerate `src/Data`.

Done: Archon Buff templates (duration and own stats) in `data.archonBuffs`, written by `Export/Scripts/miscdata.lua`
to `src/Data/Misc.lua`. The infusion constants (BaseMaximumInfusionCount, BaseInfusionDurationMs,
InfusionRemnantBaseDuration) were already in `data.gameConstants`.

### Phase 6: Measurement in the game (ongoing)

- Check Phase 3 mechanics and calibrate Phase 4 defaults against the game, as described under
  [Validation](#validation).
- Meta skills' Energy (Phase 2 progress, `metaEnergyTrigger`):
  - The Ailment Threshold factor, which decides whether the Energy trigger can leave the approximations: Cast on Critical with one
    known Spell (Fireball, 120 Energy), Critical Hits of known damage against an enemy of known Ailment Threshold (a target dummy,
    or a monster whose threshold is known), counting the Critical Hits per trigger. A Hit for 5% of the threshold should give
    5 × Power × 1.57 Energy (gem level 20) under the reading in the code, 0.05 × that under the fraction reading. Also: is the
    percentage capped?
  - Whether the Energy needed is per base or per modified cast time (the same test with cast speed).
  - Whether Energy beyond the maximum is lost (one trigger per event), and whether a trigger at maximum Energy waits or is wasted
    while the Spell is on cooldown.
  - Invocations: how many triggers one use spends (all the stored Energy pays for, or one), and Ignite's threshold percentage
    (Ignite damage over its duration is assumed).
  - Whether the meta support's 0.2 s trigger cooldown adds to the Spell's own cooldown (CalcActiveSkill adds it).
- Supports that trigger their own skill (Phase 2 progress, `supportTrigger`):
  - Coursing Current and Static Shocks: do they hit the Shocked enemy itself (the texts say "nearby Drenched enemies" and "pulses
    towards nearby enemies")? If not, their single-target DPS is 0 and the modelled rate only counts for packs. How many Static Shocks
    pulses reach a target per trigger (4 s, a pulse every 0.65 s)?
  - Impending Doom: does recasting the Curse before it expires count as the Curse expiring (then Doom Blast follows the cast rate), or
    does it refresh it (one Doom Blast per duration, the modelled rule)? Does the 1.5 s Curse delay add to the cycle?
  - Mana Flare, Volcanic Eruption (one stored use): is an event during the cooldown lost, as modelled, or queued?
  - Fan the Flames / Volcanic Eruption: do Ignites from other skills count (they do in the model only through *Is the enemy Ignited?*)?
  - Do Critical Hits of a meta-triggered Spell (Cast on Critical + Fireball + Mana Flare) trigger Mana Flare? The model says no.

### Skills from items and the tree without damage in the optimizer (November 2026)

Screen of every skill that only a unique item (91 uniques) or a passive node (45 nodes) grants and that is not also a gem: 101 skills, 8 classes
at level 95, then a quick optimiser run of 66 of them (the 39 that deal damage with a bare character, and 27 damage, spell, attack or minion skills
that didn't). 47 runs scored; 19 stopped with "The skill deals no damage in this setup". Of the 101, 63 showed no damage of their own in the bare
setup. Everything below that is marked done is only calculated with Use approximations on, with them off the numbers are bit-identical (checked by dumping
every numeric main output value before and after, on a build with each skill as the main skill).

Second round (same month): 20 of the skills that stopped with no damage were run again on the merged code (level 95, roll 0.6, item level 75, `--assume
sustained`, approximations on, 2 rounds, tree skills rares only), first on the code of the first round and again after the rule corrections, the hits
per cast, the Mad Flight and Large Star approximations, the Archon uptime and the Midnight Zenith source (second figure): Apocalypse 31.0M / 31.0M (89% of it
Ignite DPS, see item 7), Archon of Chayula 0.60M / 19.7M, Elemental Storm 5.25M / 9.74M, The Stars Answer 2.75M / 4.17M, Cast on Block 3.60M / 3.60M, Mist
Raven 0.22M / 2.33M, Void Illusion 2.20M, Elemental Expression 0.88M / 1.38M, Valako's Charge 0.96M, Runic Tempering 0.55M, Volatile Dead 0.21M (1.14M with
`--per-second`), Spiraling Conspiracy 43k, Harbinger of Madness 37k, Midnight Zenith none / 10k: 14 of 20 score. Still no damage: Inevitable Agony (no hit of
its own), Feast of Flesh, Sigil of Power, Time Freeze, Time Snap, Navira (all utility). These are quick-run scores, not verified builds; the jumps of Archon
(33 times) and Mist Raven (10 times) come from the new approximations and their assumed defaults (all Hits of the tornado land, 25% of Mad Flight's duration),
and the Archon figure has not been examined for the kind of Ignite share that Apocalypse's has.

**1. Calculation gaps with a direct fix**

- *Skills whose damage sits in another stat set.* Volatile Dead (Enezun's Charge) has three stat sets: "Volatile Dead" (no damage), "Explosion" and
  "Core" (both with Fire damage). The engine calculates the selected stat set (the program's own "Stat set" choice, one at a time), set 1 by default, so
  the skill showed 0 although it hits. **Done:** when the selected set deals nothing the optimiser selects the best of the others (`chooseStatSet`, after
  the weapon step; a set that deals damage is left alone, so other builds are unchanged). Not done: the sum of the sets that hit (Explosion + Core happen
  in one cast), which the program doesn't show either, and a census of the gem skills for the same pattern.
- *A skill that deals nothing itself but is one of several in its group* (Void Illusion's buff and explosion, The Stars Answer's Starfall, Apocalypse's
  disasters, Archon's Chayula's Will): **done** (`chooseGroupSkill`): when the selected skill deals nothing the best of the group's others is selected, a
  triggered one if none deals damage yet (an Attack without a weapon); a meta skill's group is left to `optimizeMetaSpell`.
- *Companion skills.* **Spiraling Conspiracy:** already counted: the flock's damage over time is in the minion's Combined DPS (182 at level 95 bare), it only
  reads as 0 in Total DPS because it is no Hit (regression test in `TestRavenMinions_spec.lua`). **Mist Raven: done:** the summon skill had no minion list
  (the Export text lacked `#minionList MistRaven`), so no minion existed; now `minionList` and a new `minionSkillList` (Mad Flight only: the flock's swarm
  aura belongs to Spiraling Conspiracy) are set, with a `#minionSkillList` exporter directive (edited by hand, the exporter was not run). Its Command skill
  has no damage of its own, as Kelari's. **Mad Flight's hits per use: done as an approximation** (Use approximations on): the data says the flock hits every
  0.12 s (`tangmazu_mad_flight_damage_tick_delay_ms`) for the 5 s the mirrors last, the engine counts one Hit; hits per use = duration / tick x the new input
  *Mad Flight: enemy between the mirrors (%)* (default 25, conservative: 100% counts about 41 Hits and raises the damage about 40 times), at least one. A quick
  run of Mist Raven goes from 626 to 6,541. Open: community sources call the Auspex raven's command "Mirror Breaker", a dive with an explosion (one Hit and an
  explosion, not a Hit train): unreconciled; the ravens it spends; `companionReservation` (Spirit).

**2. Damage that depends on an event rate PoB has no model of: approximations (Use approximations on)**

Same method as the support triggers (Phase 2): a rate from the numbers of the build's own skills or from the approximation inputs, capped by the skill's
cooldown, with a message in the calculation. Every assumed default is a `ponytail:` comment in the code.

- *Elemental Storm* (Stormweaver node): **done.** The two node lines are one parsed modifier (ModParser.lua, ModCache entry written by the parser) that grants
  and marks the skill. Rate = Critical Hits per second of the Spell of the build with the most **that deals Elemental damage** (poe2db and the skill's own
  description: a Hit without Elemental damage doesn't trigger it; `eventSource` takes a filter on the source's calculated record, `record.dealsElemental`, and
  the breakdown names the Hit's highest element), any socket group (`sourceCandidates` / `eventSource`, shared with the meta Energy), capped by the 3 s
  cooldown with one stored use (the alignment simulation). A source without Elemental damage gives 0 triggers with a message. The skill has one stat set per
  element, the optimiser selects the best one (`chooseStatSet`; the storm's element still is the selected set's: upgrade = `chooseStatSet` following
  `record.element`). Its damage follows the trigger rate: storms alive = min(`number_of_tornados_allowed`, triggers per second x duration) times a Hit every
  250 ms (`ObjectsAlive`, CalcOffence.lua, only for a skill that states an object limit and has a duration). The optimiser adds the trigger source
  (`optimizeTriggerSource`): a socket group "Trigger source" with a Fire, Cold or Lightning Spell that raises the trigger rate and the main score, supports
  found for it; generic for any rule with a `source`. Ceiling: the average count of storms (a Poisson count capped at the limit is a little lower near the
  cap). Duration 5 s, radius 1.8 m, no Critical Hits (poe2db).
- *Elemental Expression* (Invoker node, "Trigger Elemental Expression on Melee Critical Hit"): **done.** Source = the Melee Attack of the build with the most
  Critical Hits per second; each stat set gets its attribute's share of Strength + Dexterity + Intelligence (explosion Strength, wave Intelligence, bolt
  Dexterity; the first set, the roll, takes the whole rate); the data has 100 in every set, so "proportional" is read as a plain share. Open: the game's
  formula.
- *Valako's Charge* (Lightning Coil): **done.** Rate = enemy Hits on you per second x *Enemy Hits that deal Lightning damage (%)* (new option, default 20,
  an assumed one of five damage types) x the share of the charge one such Hit fills (`cast_on_damage_taken_threshold` is a damage amount: enemy Lightning
  damage less your resistance over it, at most 1), then the 1 s cooldown. Open: other damage taken modifiers, a Lightning share read from the enemy.
- *Runic Tempering* (Serle's Grit): **done.** Backlashes per second = min(enemy Hits on you per second, 1 / the 0.4 s cooldown), each the hidden Thorns
  skill's Average Damage (it scales with the plates); shown as Total DPS and `BacklashDPS`. New option *Runic Plates while channelling*, default 4 (the
  maximum; the existing plates input wins): the plate gain rate isn't in the data. Assumes every Hit backlashes. Open: both, to be measured in the game.
- *Void Illusion* (node): **done.** The hidden skill `VoidIllusionSpawnPlayer` is the explosion; rate = min(dodge rolls per second (new option, default
  0.2), enemy Hits on you per second), then the 4 s cooldown with 3 stored uses. Every Hit is taken to land on a copy while copies exist.
- *The Stars Answer* (item): **done.** Starfall every `walking_calamity_spawn_meteor_every_ms` (300 ms), +50% per enemy in the radius after the first, at
  most +200%; enemies around you is a new input, default 1 (no bonus). Every 15th meteor is a large star. The damage is the group's selected skill
  (`chooseGroupSkill`); the other stat set's damage is added in its own environment (`statSetAverageDamage`, one extra calculation per Starfall
  calculation) at its share, so the total is the rate x (14/15 x Small Star + 1/15 x Large Star) whichever set is selected (the Small Star alone was 84% at
  one enemy). Ceiling: the large star's 5 s duration isn't multiplied (each star is one Hit of its stat set).
- *Apocalypse* and *Archon of Chayula* (nodes): **done.** Glory per second = Hits per second of the build's skill with the most Elemental (Chaos) Hits x
  `active_skill_generates_mp_%_glory_per_..._hit` x the enemy's Power (`enemyPower`: 20 with the boss options, 5 Rare, 2 Magic, else 1; the "mp" is read as
  Monster Power, unverified), time to fill = 100 / that, uptime = duration (12 s; Archon 10 s) / (duration + time to fill), one trigger per 750 ms (Archon:
  Chayula's Will every 3 s) during the buff, the disaster picked at random (a third each). **Hits per cast** (a `dpsMultiplier` where the rate is set,
  numbers from the data): Hailstorm 9 bolts (`unleash_blizzard_number_of_bolts`), Crash Lightning 3 pulses (`unleash_static_field_number_of_pluses`),
  Chayula's Will 40 Hits (8 s tornado / 200 ms); Meteor (one impact) and Crash Lightning's Final Strike set stay one Hit. Example (Spark 20, Druid): Hailstorm
  Total DPS 50 to 454, Crash Lightning 61 to 183, Chayula's Will 2.4 to 104. **One Archon uptime:** with Chayula's Will as the main skill the Glory uptime
  (`calcs.chayulaGlory`) is also the uptime of CalcPerform's Archon Buff approximation (`doActorMisc`), so the buff's effects, the "also grant" parts and the
  tornado's rate share it; a configured Archon Buff wins; with no Chaos Hits nothing changes. Ceilings: all Hits land on the one enemy (a Hailstorm's bolts
  are 8 wide in a radius of 20: an upper bound), the tornado is assumed to hit for its whole duration, the Final Strike's damage includes the pulse range.
  Open: a build whose main skill is not Chayula's Will gets no Glory-fed Archon Buff, the tornado's own damage is scaled by the uptime of the buff it only
  exists inside (an undercount), Glory building during the buff is ignored.
- *Midnight Zenith* (Eventide Petals): **done.** Arctic Petals per second = Critical Hits per second x seeds per Critical Hit on a Rare or Unique enemy, plus
  Critical kills (kills per second x the crit share); 10 Petals make 5 Ice Crystals, capped by the crystal limit over its duration; damage in stat set 2
  ("Crystal"). The optimiser run showed no damage because both stat sets scored 0 without a source (so `chooseStatSet` selected nothing) and
  `optimizeTriggerSource` only read the `supportTriggerEvents` rules with a `source`: it now also reads `calcs.intervalSourceRules` (one entry for this
  skill: any skill that hits), selects the Crystal set once the source exists and gives the source its supports. A quick run scores 549 (the batch run
  10,096), with Ball Lightning as the source. The same rule was tried for Apocalypse and Archon and removed (the auxiliary step already finds a Hit skill,
  scores did not improve). Open: the crystals per consumption reading is unverified, the source is chosen after the weapon step.
- *Inevitable Agony* (node): **done as a modifier, no hit of its own.** A `DamageTaken` MORE mod on Hits goes on the enemy: the recorded share (25%) x the new
  input *Debuff duration the enemy survives (%)* (default 100). The engine rounds MORE modifiers to whole percent. It raises the score of every other skill
  once the node is allocated; the optimiser's auxiliary search doesn't take node skills as candidates, so a run with it as the main skill has nothing to
  score.
- *Meta skills*: **Spell sockets done.** `optimizeMetaSpell` tries every Triggerable Spell gem in the group (the engine scores the ones a meta skill can't
  trigger 0), keeps the best and selects it; `addSpells` then adds Spells while the group's Full DPS rises (score = the group's Full DPS, `addGroupTotal`),
  at most `maxMetaSpells` = 3; a group whose summed Energy exceeds the maximum triggers nothing, so such a Spell scores 0. Spell supports apply to every Spell
  of the group. Cast on Block (Svalinn) and Cast on Critical build with it. The cap is an assumption (poe2db only says "one or more Skill Gems") **and it is
  binding:** a quick probe gave Cast on Critical 294k at 3 Spells, 605k at 4 and 633k at 6, Cast on Block 108k at 3 and 284k at 4; the jump comes from a curse
  (Elemental Weakness) counted as a Spell that raises the other Spells' Full DPS, so a higher cap would inflate scores wherever a curse is among them.
  **Spirit Vessel: open, blocked by data:** the engine calculates nothing for the companion (the socketed skills appear as separate player skills, disabled
  without a Talisman weapon). Missing: the Spirit Vessel monster in `Export/Minions/Minions.txt` (its Metadata path isn't in the repo) and the exporter run, a
  `minionList`, a minion skill list built from the socketed Bear / Werewolf / Wyvern gems (`minionSkillList` is static), and the 20% per socketed skill
  mapping; using the player's own damage x 1.2 per skill was judged not a clean approximation. The optimiser step would follow `optimizeMetaSpell` (19 gems
  with those skill types, Pounce and Ferocious Roar are Meta and excluded). **RE-EXAMINED window 10 (A14): still blocked, and the blocker is deeper than data.** `spiritvessel.ot` does exist on disk (untracked) and the exporter's `getOTStats` can read `.ot` files directly, but the `.ot` carries only behaviour flags (`uses_owners_skill_gems = 1`, `ignore_skill_weapon_restrictions`, `no_mana_cost`) — no Life/Damage, because the Spirit Vessel is a shapeshift companion whose stats and skill list derive **dynamically from the player's socketed Bear/Werewolf/Wyvern gems** (20% per socketed skill). The engine's minion model is the opposite: Minions.txt references static monster Metadata, `minionSkillList` is static per minion, and no confirmed implementation derives a minion's skills/stats from the player's socket gems — so there is no analogy to copy (the player-damage×1.2 guess was already rejected as unclean). A real build is a new gem-derived companion minion model, not stat wiring.

**3. Correct as they are: no hit of their own (not gaps)**

Auras and buffs, whose effect on the other skills is what counts, and utility: Align Fate, Azmerian Wolf (it is Discipline), Blood Boil, Demon Form,
Discipline, Encase in Jade, Feast of Flesh (recovery), Future-Past, Heart of Ice, Impurity, Into the Breach, Life Remnants, Malice, Mana Drain, Meditate,
Mirror of Refraction, Primal Bounty, Purity of Fire / Ice / Lightning, Rite of Restoration, Ritual Sacrifice, Sanguine Revelry, Sorcery Ward, Temporal Rift,
Time Freeze, Time Snap (resets the cooldowns of the other skills), Navira (restorative), Virtuous Barrier, Wildwood's Gifts, Mirage Deadeye. Four are buffs
that matter for damage; checked: *Sigil of Power* is applied (its skill statMap; 4 stages give about x1.40 Spell damage, the default of 1 stage x1.10; the stage
count is the manual "Stages" option, the mana-spent rule isn't modelled); *Unbound Avatar* was not applied and is now (three stats mapped as a buff gated on
the "Are you Unbound?" option: 40% more Elemental damage, 80% more Ignite and Shock chance, 40% more Freeze and Electrocute buildup; an Ice Strike probe went
37.4 to 51.1 Total DPS; how long you are Unbound isn't modelled); *Temper Weapon* is not applied (it channels to make Attacks trigger a hidden Combust Hit,
`TemperWeaponCombustionPlayer`: it needs a trigger rule like Elemental Expression's); *Archon of Chayula's buff* only applies through the manual option or
the Glory rule above. An item or node granted group is never removed by the optimiser ("no longer contributes" only touches auxiliary groups); the granting
item is only removed when the full calculation shows no contribution, and the buff counts there.

**4. Limits of the screen and of the setup**

- Item skills were run on one class chosen by skill type (Witch for Spells, Warrior for melee, ...) where the bare-setup damage didn't name a best class;
  a better class may exist.
- "Main Hand weapon is not usable with this skill" in the bare setup (Crushing Fear, Hollow Focus / Form / Resonance, Manifest Weapon, Temper Weapon,
  Archon of Chayula, Mirage Deadeye) is not a gap: the weapon search equips a fitting weapon first, and the first four scored.
- The first unique that fits is equipped; a skill that several uniques grant (Parry on ten bucklers) is built around the first by name.
- The trigger source group is chosen once per round at its start, after the weapon step: a one-round run can pick a poor source with weak gear; the supports
  of the source are chosen by the main skill's score.

**5. Average damage instead of DPS.** 58 gem skills carry `base_skill_show_average_damage_instead_of_dps` (Comet, Firestorm, Flameblast, Ice Nova, Solar
Orb, Volatile Dead, Icestorm, Walking Calamity, the grenades, the slams and strikes, ...), and so do the triggered skills of Apocalypse, The Stars Answer and
others. For them the engine's Combined DPS is the average damage per use (plus the ailment damage per use), not per second. poe2db shows that only some of
them are single-use skills (Comet and Flameblast have a cooldown or channel; Ice Nova and Firestorm have none and are cast on cast time), for those per
second is the fair comparison. `--per-second` (`perSecond`) scores them x TotalDPS / AverageDamage (the cast rate, cooldown or trigger rate); the default
stays what the program shows (a main skill that is not a show-average skill, such as Apocalypse's Fire disaster, is unaffected). The Comet and Firestorm
results in docs/buildOptimizerRuns.md are per cast and have not been run again per second.

**7. Scores dominated by ailment DPS: Apocalypse and Void Illusion.** Hit DPS and ailment DPS of the second-round builds (Combined DPS minus Total DPS is the
ailment and damage over time part): Apocalypse 31.0M = 3.26M Hits + 27.7M Ignite (89%), Void Illusion 2.20M = 0.30M + 0.80M Bleed + 0.99M Poison (86%), The
Stars Answer 4.17M (31% Bleed), Valako's Charge 0.96M (19%), Midnight Zenith 10k (15%), Cast on Block 12%; Archon of Chayula 19.7M, Elemental Storm 9.74M,
Elemental Expression 1.38M and Runic Tempering 0.55M are 95% Hits. The Apocalypse Ignite is PoB's own Ignite model on that build, not the trigger
approximations: the Ignite magnitude effect is 6.5 (66% from six jewels, 30 + 12 + 12% from the tree, the rest from modifiers I did not trace to a
source), the Ignite effect multiplier 2.26, a single Ignite (the stack limit is 1) deals 258M over 9.3 s from the Critical Hit average (16.2M Fire), 31 times
the 8.3M average Hit; Eternal Flame I ("Ignites inflicted less often but last longer") sets the 9.3 s. Whether PoB's model gives the right figure for such a
build is not checked, and no check was made that a triggered skill's Ignite uptime (one Ignite per 2.5 s trigger, 9.3 s long) is right; read an Ignite- or
ailment-dominated score as an upper bound, and compare triggered skills by `--metric TotalDPS` (Hits only). The Archon figure is instead the hits per cast
(40 Tornado Hits) and the Glory uptime at their defaults: the 33 times jump from 0.60M comes from there.

**6. Checked against public sources (poe2db, November 2026; the wiki refused automated access)**

Confirmed: Living Lightning (limits 5 / 8, 30 s, cooldown 0.2 s with 5 / 8 stored uses, 3 attacks 0.14 s apart), the Mana Flare, Coursing Current, Static
Shocks, Volcanic Eruption and Fiery Death triggers and cooldowns, Cast on Critical's 1 Energy per Power, Cast on Block's 25, Invocation's 500, Monster Power
Rare 5 and Unique 20. To change: Elemental Storm needs Elemental damage on the Hit (above); Magic monsters have Power 2 (done: the option "Is the enemy Magic?" and one `enemyPower()`; "Is the enemy Rare?" is now also shown with approximations);
Spellslinger gains 2 Energy per 0.1 s of base cast time (checked: the data is 20 centienergy per 10 ms and the code uses it); Impending Doom's "(3-4) Times" is
the stored uses by gem level (3 at levels 1-9, 4 at 10-20, 7 at 40; the code uses the per-level value); **Cast on Melee Kill gave 3 Energy per kill where the
game gives 300** (the stat description has no divisor and `SkillStatMap` divided by 100; fixed, with approximations on it now triggers once per kill; whether
the 300 is scaled by Monster Power is not settled); "Hit" versus "damage" for Living Lightning's trigger, the per-target cooldown and the stored uses of Mana Flare, Volcanic Eruption
and Elemental Storm are not stated. Unverifiable without the game, and the riskiest: the Ailment Threshold factor of the Critical Hit and Ignite Energy
("a percentage as a number", it scales every Cast on Critical rate; Phase 6), and every default input above.

### Skills that failed in the never-tried screen (November 2026)

A screen of 157 skills never run before (level 95, one class each, rares only) gave 123 scores and 34 failures. All 34 stopped with "The skill deals no damage in
this setup" except the three grenades, which hit the watchdog. Sorted by cause:

- **Skills without damage of their own (expected, 25):** curses and marks (Despair, Enfeeble, Temporal Chains, Vulnerability, Elemental Weakness), offerings
  (Bone, Pain, Soul), Arctic Armour, Refutation, Repulsion, Runic Reprieve, Sacrifice, the empowering buffs Barrage (empowers the next Bow or Spear
  Attack), Mana Tempest (empowers Mana-costing Spells), Triskelion Cascade (empowers the next Cascadable Spell), and ward/life-utility and summon skills
  the default search cannot exercise as an attacker: Animus Exchange (spend Life, recover Runic Ward), Eternal March (Revive Minions with Runic Ward),
  Grim Feast (Reviving Minions store Life in a Grim Remnant), Hollow Shell (Runic Ward pulse grants Allies Guard), Skeletal Cleric (heals and revives Minions),
  Summon Spectre, Tamed Companion (summon a Reviving Beast Companion), Tame Beast (engulf and capture a rare beast), Verisium Manifestations (Runic Ward
  summons a short-lived Minion). Their effect belongs to the skill they empower or the Minion they summon; the optimiser does not yet put them next to a
  damage skill as an auxiliary for a chosen main skill (it does for curses and marks), and the Minion/Companion effect has no default-search path.
- **Persistent buffs that make another skill deal damage (open, calculation gap):** Mirage Archer (a Meta skill: a dodge roll creates a Mirage that uses
  the socketed ranged Attacks), Trail of Caltrops (caltrops on dodge), Briarpatch (stores Physical Attack damage, a Spell turns it into Thorny Ground).
  Approximation, same pattern as the dodge-roll input: Mirage Archer = the group's Attack Full DPS x Mirage uptime from *Dodge rolls per second*; Caltrops =
  hits per dodge x the dodge input; Briarpatch = stored share of Physical Attack damage x Spell casts per second.

  **A3 adjudication (2026-12-08, task #8) — Mirage Archer is ALREADY IMPLEMENTED; its calc is disabled upstream.**
  Contrary to the "open calculation gap" label above, pob2 has a complete dedicated Mirage model:
  `src/Modules/CalcMirages.lua` (`calcs.mirages`) handles Mirage Archer (`triggeredByMirageArcher`;
  count `MirageArcherMaxCount` fed by ModParser:3096 "+X to maximum number of summoned mirage
  archers"; gem damage via the gem statMap `support_lingering_mirage_damage_+%_final` → Damage MORE
  −30), plus Reflection/Saviour, Tawhoa's Chosen, Sacred Wisps, and General's Cry. Display stats exist
  (BuildDisplayStats: MirageDPS / MirageBurningGroundDPS / MirageCausticGroundDPS) and the trigger is
  wired (SkillStatMap:437: `MirageArcherCanUse` → `triggeredByMirageArcher`). **BUT the calc invocation
  is disabled upstream** — CalcPerform.lua:4157 `--if not calcs.mirages(env) then` under "TURNING OFF
  CALC TRIGGERS AND MIRAGES FOR TIME BEING" (commit 601768bd1, PR #2586, 2026-11-10; predates this
  job), so the mechanic currently produces NO output. 1.0 renamed Mirage Archer → **Projected Mirage**
  (Reservation Efficiency 40%→20%, official notes L1040/L682) — a data note for re-enable. (`MirageArcherLessDamage`/
  `MirageArcherLessAttackSpeed` are read by CalcMirages but never set — vestigial; the gem uses the
  direct Damage MORE instead.) **Decision needed (task #8 blocked):** (a) re-enable `calcs.mirages`
  (entity model; risky — disabled upstream intentionally, no Mirage spec, changes output for all
  Mirage builds, needs full-suite verification); (b) build the dodge-roll approximation above (time-
  based DPS × uptime via `approxDodgeRollsPerSecond`, ConfigOptions:137, already used by Void
  Illusion); or (c) leave disabled (respect upstream). Not re-enabled unilaterally — overriding an
  intentional upstream disable without a spec risks regressions.

  **A3 focused window (window 11, 2026-12-08) — adjudicated: (c) respect upstream. CLOSED.**
  - The disable is deliberate and recent: it landed in `601768bd1` ("Update DLLs to
    SimpleGraphic-v2.5.6"), the same commit family that refreshed the 1.0 gem data, and
    CalcMirages.lua (421 lines, complete: calculateMirage, copyActiveSkill, `usedByMirage`
    condition, display stats) has not been touched since. "FOR TIME BEING" reads as upstream
    knowing the mirage/trigger output was not yet trustworthy and intending to re-verify.
  - (a) Re-enabling unilaterally is rejected: no spec exists to validate against, and the
    adjudication above warns a deliberate upstream disable must not be overridden without one.
  - (b) A parallel dodge-roll approximation is rejected on the reuse ladder: CalcMirages already
    IS the engine model (the D12 table's "Mirage Archer engine model → totem entity model" row is
    obsolete — nothing to build); a second approximation would duplicate existing code and
    double-count the moment upstream re-enables.
  - Revisit trigger: upstream re-enables the call, or the user explicitly approves re-enabling —
    then run the full suite + reload check + output-diff review before believing any mirage number.
  - 1.0 data note stands (recorded above): "Mirage Archer" → "Projected Mirage", reservation
    efficiency 40%→20%. Trail of Footfalls: no 1.0 support gem found — dead-end, no model needed.

  **A4/A5 adjudication (2026-12-08, tasks #9/#10) — dodge/ground hazard entities need focused engine windows.**
  A4 Trail of Caltrops: a dodge-/projectile-triggered hazard that "maims and deals Attack area damage
  when triggered" (TriggeredTrailOfCaltropsPlayer, act_dex.lua:9899; max 20 active). The 4 census
  trigger stats (caltrops_on_dodge_X_triggers / caltrops_on_dodge_first_trigger_at_%_dodge /
  trigger_caltrops_at_end_of_projectile_flight / generic_ongoing_trigger_does_not_use_energy) are
  unmapped (absent from SkillStatMap) and have NO damage consumer — pob2 has no Caltrops hazard-damage
  model, and the triggered-skill calc (calcs.triggers) is mostly disabled upstream (only
  metaEnergyTrigger/supportTrigger re-enabled, CalcPerform.lua:4152-4156). A5 Briarpatch: only partial
  handling exists (thorns-damage mod re-flag onto the spell, ThornsDamageApplyToSpellDamage,
  CalcOffence.lua:931-938); the core "stores a share of Physical Attack damage, casts it as a Thorny
  Ground spell" model needs a damage-store accumulator + ground-patch model (the A2 ground-coverage
  issue — ground patches are inert without a coverage model). Both are substantial engine builds
  (hazard-damage / damage-store + ground patches), not stat-wiring; the gap-plan approximation shapes
  above ("hits per dodge × dodge input"; "stored share × Spell casts per second") are the build paths
  for a focused window. Tasks #9/#10 blocked pending those windows.

  **Window 11 (2026-12-08) verification + closure — A4 (task #10) and A5 (task #11) stay blocked,
  deferred to a dedicated hazard/ground window. No honest stat-wiring shortcut exists for either.**
  **UPDATE (Window 12, 2026-12-08): A4 BUILT as a config-gated approximation under the D12 analogy
  policy (D12 addendum 2, user directive 2026-12-07) — see the Window 12 block at the end of this
  file. A5 stays blocked.**
  **UPDATE (Window 13, 2026-12-08): A5 BUILT as a config-gated approximation under the same
  D12 analogy policy — see the Window 13 block at the end of this file. A6/A7/A8 + warcry-echo
  adjudicated as model blockers (Window 13 block).**
  - A4 — the hazard DAMAGE channel already exists and is complete: `is_hazard` → `CanCreateHazards`
    (SkillStatMap:1874) → `HazardRearmChance` → `DPS MORE` (CalcOffence:1702-1709), with the user
    input `multiplierHazardsTriggeredRecently` (ConfigOptions:1819-1821) and the item/passive line
    "hazards have X% chance to rearm" (ModParser:4949). The Caltrops skill data is complete too
    (weapon physical damage × baseMultiplier 0.35→6.33, area 5/8, `global_maim_on_hit`, 8 s duration).
    The missing piece is purely the TRIGGER SOURCE: `triggered_by_generic_ongoing_trigger` maps to
    `skill("triggeredByMeta", true)` (SkillStatMap:195-197), but metaEnergyTrigger never fires for
    Caltrops because TrailOfCaltropsPlayer carries `GeneratesEnergy` without `SkillType.Meta`
    (CalcTriggers:1575-1581 requires both). Two unresolved items make this a window, not a wiring:
    (i) the integration path is untraced — `calcs.offence` runs for `mainSkill` only
    (CalcPerform:4158/4173), so how a hidden triggered skill earns its damage pass must be traced
    end-to-end before a source handler can be trusted; (ii) `caltrops_on_dodge_X_triggers` (=3)
    semantics have no readable source (Reddit blocked). The buff-side placement stats
    (first_trigger_at_%=5, trigger_interval_%=20) and `global_maim_on_hit` (no enemy-movement-speed
    channel — A2 finding) all wait on that source. Build path: dodge-trigger source handler
    (supportTrigger pattern) + config-gated coverage share (A1 fissure pattern, default 0) +
    X_triggers mapping + mainSkill-integration trace.
  - A5 — re-confirmed: the only Briarpatch handling is the thorns-mod re-flag (CalcOffence:931-938,
    verified verbatim). The damage-store accumulator (stored share of Physical Attack damage) and the
    Thorny Ground patch both lack a model, and the ground patch is inert without the A2 coverage
    simulation (A2 window: CLOSED, kind-3 future window). Build path recorded earlier: ComboStacks
    accumulator precedent (064dcbdb8) for the store; ground share via the future coverage window.

  **A6/A7/A8 adjudication (2026-12-08, tasks #11/#12/#13) — summon/entity/orb-spawn mechanics, same engine-window category.**
  A6 Toads: a summon damage model is needed (Toad count → uptime share + Toad Elec/Phys reduction +
  Toad damage); no toad damage model exists (the Data.lua/PassiveTreeView "toad" matches are not damage
  calcs; census spawn_doedre_toads_on_cursed_ground is Doedre's Undoing spawn, not a damage model). A7
  Haemocrystals: Blood-Crystal entity damage (consume bleed → crystals → damage); no calc-module
  presence; census consume_bleed_to_create_X_haemocrystals /
  haemocrystals_X_additional_crystals_on_consuming_aggravated_bleed unmapped. A8 Remnants/Darkness:
  diverse orb-spawn remnant stats (Grim/Mana/Ward/Rip/Haemocrystals/Doedre's Toads) unmapped; the
  approxFireRemnantsPerSecond slot (ConfigOptions:186) is for Fire Infusion, a different mechanic. All
  three need substantial builds (summon-damage / entity-damage / spawn-approx), not stat-wiring. Tasks
  #11/#12/#13 blocked pending focused engine windows.

  **Window 11 (2026-12-08) verification + closure — A6 (task #12), A7 (task #13), A8 (task #14)
  stay blocked, deferred to the D12 entity-model window (table row "Haemocrystals / Caltrops-support /
  Toads / Remnants entity models", shape = E1 consume-event + entity-with-timer, detonation timer ≈
  Earthquake aftershock delay; research need = in-game entity rates). Re-verified this window:**
  - A6 Toads: the only "toad" matches in Modules/Classes are substring false positives
    (`toAddGems`, `modToAddNumber`); no toad damage/reduction model exists. Confirmed.
  - A7 Haemocrystals: zero matches for haemocrystal/blood_crystal across Modules/Classes/SkillStatMap;
    no entity-damage model exists. Confirmed.
  - A8 Remnants: one nuance found — the resource-remnant channel DOES exist
    (`SkillType.GeneratesRemnants` → `RemnantEffect` / `LifeGainPerRemnant` / `ManaGainPerRemnant`,
    CalcOffence:1715-1740), and `approxFireRemnantsPerSecond` (ConfigOptions:190) is explicitly the
    Fire Infusion input. The gap is the ORB-SPAWN remnants (Grim/Mana/Ward/Rip/Toads/Haemocrystals):
    spawn-approx with no channel, confirmed. The D12 shape (entity-with-timer) covers the spawn side.
  **Update (D-014 increments 3+4, commits 875c685a3 + 8a2b7b6e2):** the orb-spawn recovery side is
  built for Ward (Remnants of Kalguur, inc 3), Life (Life Remnants) and Mana (Mana Remnants, inc 4):
  7 channels moved to SkillStatMap, the approxRemnantPickupShare-driven recovery term in CalcPerform
  doActorMisc → output.RemnantWardRecovery / RemnantLifeRecovery / RemnantManaRecovery (life feeds the
  optimizer recoveryRate via --survivability/--recovery; mana is display-only — not a survivability
  pool). Grim Feast is the minion-revival side (revival already modelled in CalcDefence), not player
  recovery. Rip/Haemocrystals/Toads and the damage side stay open.
- **Grenades (fixed, 3 skills):** Cluster, Explosive and Voltaic Grenade scored 731, 2,810 and 1,300 with a Crossbow in the weapon step and then
  ran into the optimiser's watchdog (Lua memory 309 to 441 MB, 900 s without progress) after the first ascendancy test. The cause was not the
  calculation: the ascendancy phase of the passive tree loop could not terminate (the best candidate was a multiple-choice option node, e.g. Motoric
  Implants or Bolstering Implants under the Gemling Legionnaire ascendancy, which is not counted by CountAllocNodes, so the loop kept alternating
  between the two mutually exclusive options forever). Fixed in ac2529cf5 (stop when remaining points do not decrease, log each step): Cluster Grenade
  1.38M, Explosive Grenade 5.11M, Voltaic Grenade 2.33M. The Flash and Oil Grenade runs then completed the rares-only build and hit the watchdog in
  the one-time coverage report (no progress logged for 30+ s); the report now logs progress and the runs complete.
- **Ballistas (2, fixed; totem-damage model open):** Artillery and Siege Ballista require a Crossbow in the data, yet the weapon step offered a Bow, Staff
  or Flail and no Crossbow (the grenades, also Crossbow skills, got one), and every candidate scored 0. The cause was in `chooseGroupSkill`: the deploy
  skill's group contains an Attack-type internal projectile (Ballista Bolt) with no weapon types of its own to score, so when nothing scored the weapon step
  compared Bows. Fixed by making `chooseGroupSkill` fall back to the group's first Attack-type skill with weapon requirements (the internal projectile),
  so the weapon step compares Crossbows and the skill scores 0 only as long as no weapon is equipped. Known approximation: the engine calculates the bolt as the
  player's skill against the player's stats, so the Totem's actual behaviour (deploying, firing repeatedly over time, relocking the Totem's base stats) is
  not modelled; the number is the bolt's damage, scaled by the engine's own defaults.
- **Elemental Sundering (1, calculation gap):** the pulse deals no damage, each Consumed Freeze, Shock or Ignite makes an explosion of that element. Needs a
  Consume model: explosions per use = ailments on nearby enemies x the share of enemies that carry one (an approximation input).

The top of the screen needs a caution: of the 16 best-scoring Meta skills (Pounce 42.2M, Blasphemy, Spell Totem, Animus Splinters, Mortar Cannon, the
Invocations and others) all use the same Detonate Dead, Hexblast and Profane Ritual Spells, so their score is the Spells' and says nothing about the
skill; Lightning Warp (35.1M) scores more than its own Combined DPS (5.5M) under `--per-second` and is suspect (the cull explosion is probably counted
per use and scaled by a wrong TotalDPS/AverageDamage ratio).

### Optimizer and performance follow-ups

- **Search variance:** with more mechanics the optimizer's greedy search sometimes ends in a clearly
  weaker build (Stormweaver Comet 47.6M → 35.6M, Infernalist Comet 74.2M → 64.9M, although the
  earlier builds still calculate the same). Done: a round that makes the build worse is undone
  (the best build after each round is kept), and `--restarts n` / *Restarts* runs the whole search
  n times, each time with another order (the tree before the equipment on every second run) and
  tree exponents scaled by 1 - 0.05 per run, and keeps the best; the run time grows with n.
  Seeding the search from a known good build is done (`--seed <file.xml>`, `optimizer.SeedBuild`: the
  seed's equipment and gems are the start, its tree is refined). Deterministic ties: checked in November 2026, reruns don't
  differ (the same search in separate processes gave identical scores, evaluation counts and builds for Stormweaver Comet, Invoker
  Ice Strike, Deadeye Rain of Arrows and Infernalist Firestorm with uniques, runes, auxiliary skills, flasks and weapon sets; two
  `--jobs 3` runs of Stormweaver Comet saved byte-identical builds). Not checked: `--thorough`, `--unique-variants`, `--restarts`,
  level 100 builds; if a rerun differs there, the `pairs` loops over `data.gems`, `data.itemBases` and the unique list are the first suspects.
- **Skills from items and the tree:** done (November 2026). `--skill` can name a skill that a unique or a passive node grants (91 uniques, 45 nodes
  in the data); the optimiser equips / allocates the source, selects the group the program makes for it and freezes the source for the whole search
  (`optimizer.SetupCharacter` pin; `equip`, `unequip`, `eval` rejecting candidates that change it, the ascendancy step, the tree refinement). See docs/buildOptimizer.md. Still open: unique variants and rolls for the
  granting item, the search choosing between several uniques that grant the same skill by their value for the build (it equips the first that fits;
  swapping the frozen item for a better one that grants the same skill would need the skill group's supports carried over to the new item's group),
  and a name list of every skill the optimiser can start from, for batch runs.
- **Speed:** one evaluation takes about 2–4 ms of branchy Lua over modifier tables; a GPU port would
  mean a second engine and isn't worth it. In order: (1) profile an optimizer run to find the hot
  paths (likely modifier lookups and environment setup), (2) recalculate only what a candidate
  changes, (3) screen candidates with a fast stand-in model of stat totals (vectorisable, NumPy is
  enough) and verify the best few with the full calculation, (4) more parallel workers per run.
  Progress on (1): the profile is flat (no function above ~10%), about two thirds of the time runs in
  JIT-compiled code, and the one big structural cost is that a build with skill groups in both weapon
  sets runs initEnv twice per evaluation (the other set's context, CalcSetup.lua weaponSetEnv): 27-35%
  of an evaluation. Done, outputs bit-identical: the default of 100 side traces per root trace
  (`jit.opt maxside`) ran out in the calculation code, now 5000 (Launch.lua, -8..15%); the radius jewel
  hash is cached (`getHashFromString`, -6% with radius jewels); zero flags skip the 64-bit splitting in
  `AND64` / `MatchKeywordFlags` (-2..10%). Together 2.2 / 3.4 / 2.5 ms -> 1.9 / 2.9 / 2.3 ms per
  evaluation (Blood Mage Hexblast / Titan Hammer of the Gods / Lich Skeletal Sniper, approximations
  off), 2.3 / 3.7 / 2.7 -> 2.2 / 3.0 / 2.4 with them on. Then the weapon set context reuses its
  environment's work (CalcSetup.lua `buildNodeModList`): the base mod databases when they were built in
  the context's buff mode, and both passive node
  lists when they're built from the same nodes and radius jewels (only a jewel's effect on a small or
  notable passive allocated to the other set, or on any passive from a jewel in a set socket, depends on
  the set; then the lists are rebuilt). 2.0 / 3.2 / 2.4 -> 1.7 / 2.6 / 2.1 ms (-12 / -20 / -10%) with
  approximations off, 2.4 / 3.4 / 2.4 -> 2.1 / 2.7 / 2.1 with them on (min over alternating batches in one
  process); builds without a context are unchanged. Outputs bit-identical on the benchmark builds (all
  scalars of player and minion output, MAIN / CALCS / calculator / optimizer, with node and item
  overrides); summation order could differ in the last digits, as the context's base mods now sit in the
  parent database. Checked by TestPassiveSpec ("builds a weapon set context that calculates like a fresh
  environment of its set"). Measured (November 2026, Stormweaver Spark, no radius jewels, accelerated evaluation): `buildModListForNodeList` (two calls per
  evaluation) is 8.3% of an evaluation at 60 allocated nodes and 10.6% at 120, so a delta that removed it entirely would gain at most
  that, and building the lists once instead of twice about half; radius jewel and Hulking Form builds weren't measured. Radius jewel builds (saved optimizer results with Time-Lost jewels and a second weapon set, accelerated evaluations as the optimizer
  runs them): the node lists are 10-14% of an evaluation with 1 jewel (Blood Mage Comet, Lich Hexblast) and 26-27% with 8 jewel
  functions (Titan Hammer of the Gods), in 3 calls per evaluation, not 2; the weapon set context is 20-28% of an evaluation, of it
  the item section 3-8%. The third call is the context's first ("flags") node list: the optimizer's evaluations are accelerated
  (gear candidates keep the allocated nodes, tree candidates keep the radius jewel list), so the main environment's list at that point
  holds state from the previous evaluation (granted passive nodes, stale radius jewels) that the context's fresh environment doesn't,
  and CalcSetup.lua buildNodeModList never shares it. Sharing it would change which state that list sees, so it needs a decision on
  what the flags list should contain, then an output comparison. Not started
  for that reason (the outputs would have to stay bit-identical).
  Inside the node lists (timers around the sections of `buildModListForNode`, Titan / Blood Mage Comet, ~480 node builds per
  evaluation; the timers add some overhead): no section dominates. Titan: the scaling of small passives by "increased effect of small
  passive skills" (`ScaleAddList` copying and rounding every mod of every small node) 0.31 ms of 1.05 ms, the per-node set-up and the
  first radius pass 0.21 ms, the mod loop 0.08 ms, the second radius pass 0.05 ms, the rest of the per-node steps under 0.1 ms; 0.30 ms
  outside the per-node code (the effect sum, merging each node's list, finishing the radius jewels). Comet (1 jewel): the same shape
  without the scaling. Ideas, each with its limit: reuse the scaled list of a node while its mods, the scale and the jewels are
  unchanged (up to ~10% of an evaluation on builds with that scaling, none elsewhere; stale if a node's mods change in place), and
  share the context's first node list (3-9%). Still open, in order of estimated gain: a per-candidate stat-total delta
  instead of rebuilding all node mod lists (`buildModListForNodeList` still runs twice in the main
  environment, 5-20% with radius jewels and Hulking Form-type scaling), the context's item mods for the
  slots that aren't weapons (about 6%), and the context's skill mod lists for groups the main environment
  supplies (about 4-8%; the uncomposed list is read by the weapon set checkbox validation, so they can't
  simply be skipped).
  Window-16 profile (December 2026, full optimizer run: Ranger/Deadeye Lightning Arrow, rounds 2,
  40 points, baseCandidates 3, combos + aux skills + flasks on, no uniques; temporary harness —
  timestamped `opts.log` boundaries, caller-level eval counters, timers around `initEnv` / `perform` /
  `buildModListForNodeList`, all reverted): 59,699 evaluations in ~100 s (1.7 ms each, 0 errors).
  Time split: `initEnv` 37%, `perform` 51%, everything else (item `Craft`/parse, the 69 `sync` calls'
  full OnFrame recalculation, sorts) 14%; the two node-list calls are 7 s of the 99 s (7%), matching
  the November numbers. Eval count by caller: `optimizeRunes` 24%, the support fill/polish 21%, the
  affix greedy `try` 16%, `growTree` 16%, `rankBases` 9% — the cost is spread over the whole greedy
  search, no single hot caller. Eval-count-reduction verdict, measured on this build: the retry pass
  of `craftAffixes` re-tested affixes already tested against the unchanged state (saved 2 evals here —
  the branch rarely fires because real rares leave few idle affixes; kept, it is provably
  output-identical and saves the whole re-test on idle-heavy builds), and narrowing `optimizeRunes`'
  rune pool socket by socket saved 2 evals (the `score ~= cur` relevance filter lets nearly every rune
  through on a real build, so narrowing is a no-op; reverted). Conclusion: no bounded eval-count win
  remains inside the greedy structure — every pruning candidate either changes which build is found
  or measures ~0. The remaining levers are the per-evaluation ones listed above (node-list sharing,
  context item/skill mods, per-candidate stat-total deltas), each needing the bit-identical-output
  discipline the November work established.

  **Window-B1 item-section measurement (2026-12-06): the context lever is ~1%, not ~6% — closed.
  Do not rebuild the context-item sharing.** Same config as the window-16 profile (Ranger/Deadeye
  Lightning Arrow, rounds 2, points 40, baseCandidates 3; defaults give combos+aux+flasks on, no
  uniques; reconstructed harness: `SetupCharacter` + `Optimize` with those three options, score
  gate 1162905.3 — reproduced bit-identically, 149.8 s). Temporary `os.clock()` timers around the
  three item-section spans of `calcs.initEnv` (granted-nodes/runes pre-pass, first `orderedSlots`
  loop, second loop incl. the itemModDB merge), tagged main vs context by `specEnv.pairedEnv`:
  context 18,117 inits x ~71 us = **1.29 s = 0.9%** of the run; main env 87,883 inits x ~56 us =
  **4.92 s = 3.3%** (Loop2 ~56%, Loop1 ~28%, pre ~16%). The context runs the full item section
  per eval (its specEnv carries no `accelerate`), but the absolute mass is small: sharing the
  context's non-weapon-slot mods would save ≤1% against set-dependency analysis risk — below the
  bar. The real item-section target is the main env, and sharing it across evals is exactly the
  per-candidate stat-total-delta lever (5-20% ceiling), a dedicated effort with the bit-identical
  gate. Verdict: B1 closed as measured-not-worth-it; B2 (context skill mod lists) inherits the
  same ~1%-scale skepticism until re-measured the same way.
- **Recovery in the survivability score:** effective HP is a hit pool and ignores sustain. Done as
  an option (`recoveryHorizon`, `--recovery <seconds>`, default 0 = unchanged): survivability =
  EHP x (1 + x / (1 + |x|)), x = R x horizon / (recoverable Life + ES), with R the net Life + ES
  recovery per second (regen/on-kill recovery net of degen, average recoup, leech, gain on hit). The
  saturation keeps it below 2 x EHP (an uncapped 1 Life Chaos Inoculation build with a life flask
  scored 3800 x its pool). Flask recovery is left out of R because the engine counts a flask as a
  permanent rate; upgrade path = flask recovery x the uptime its charge generation allows. Leech is
  counted at the engine's rate while hitting (a Titan survivability run reached 1100/s on 3700 Life). Still open: Energy Shield recharge, mana and runic ward
  are not in R; the horizon is a fixed number of seconds instead of a survival simulation against an enemy.

## The approximation model

For effects that depend on events, PoB calculates an **expected value** from a few
playstyle assumptions, instead of ignoring the effect or assuming it's always on.

**Inputs.** New configuration options with sensible defaults per scenario (boss / mapping):

- hits per second: from the calculation itself
- kills per second: a scenario default, editable
- enemies in Presence / nearby: a scenario default
- dodge rolls, skill uses and damage taken per second: from the calculation or a default

**Rules.** One small set of shared functions, not one approximation per modifier:

| Effect type | Expected value |
|---|---|
| Buff for D seconds with chance p per event, event rate r | uptime = 1 − e^(−p·r·D) |
| Stacking buff, max N stacks, each lasting D | average stacks ≈ min(N, p·r·D) |
| "Every T seconds, gain X" | rate 1/T. With a duration D: uptime min(1, D/T) |
| "Recover X on kill / on event" | X · p · r per second, added to recovery |
| Charge gain p per event, decay D, max N | average charges ≈ min(N, p·r·D) |
| Cooldown-limited trigger | rate = min(event rate · p, 1 / cooldown) |

**Visibility.**
- Approximations are **off by default**. They're turned on with the *Approx* button in the sidebar
  or *Use approximations* in the Configuration tab, and both stay in sync.
- Each approximated modifier gets a flag. The calcs breakdown shows these values as
  approximations ("≈").
- A configuration switch turns all approximations off, so you can compare exact and approximate
  results.
- The optimizer reports how much of a build's score comes from approximations. A build that
  depends on them shows that in its summary.

**Calibration.** The defaults for kills and enemies per second are guesses at first. Phase 6
measurements replace them. Mark them in the code with a `ponytail:` comment naming the
assumption, so they can be upgraded later.

## Validation

- **Specs.** Every parser pattern and every mechanic gets a spec with a hand-calculated result.
  The full suite runs before every commit.
- **Census.** The Phase 0 numbers are recorded per phase in this document. They may only go down.
- **Cross-checks.** Gem values per level and modifier tiers are spot-checked against poe2db after
  every export.
- **Measurement in the game** (Phase 6, ongoing):
  - Compare a few reference builds' sheet values and damage on a target dummy against PoB.
  - Measure uptime and recovery for the approximation defaults.
  - Record each test with build code, game version and result.
- **Optimizer regression.** Re-run the [optimizer batch](../buildOptimizerRuns.md) after each phase.
  Large ranking changes must come from intended mechanics, not bugs.

## Open questions

- Which game version is `src/Data` exported from, and does the exporter run on the current patch
  without schema changes? Check this before Phase 2.
- Defences (Guard, block, recovery) only help once the optimizer scores survivability as well as
  damage. That's a separate optimizer feature.
- Can poe2wiki's Cargo data be used (license and access)? Ask the wiki before building on it.

## Remaining tasks (consolidated 2026-12-04)

The active phase is **Phase 2 gem-stat wiring**: mapping census stats onto existing engine channels,
report-only stats stay report-only, inert wirings get reverted. Every increment is verified by the
triple: spec suite green, `reload_check_driver.py` bit-identical (FAILURES 0), census delta exactly
equals the stats wired. Commits stay local until the user reviews (branch was 41 ahead of
`origin/build-optimizer` at this writing; **never push without the user**).

### 1. Rebuild the working tooling (lost 2026-12-04)

The `AIProgressFolder/PathOfBuilding-PoE2/` working folder was accidentally deleted (only
`busted-toolchain` survived, restored from the git index). Needs rebuilding before the next wiring
increment:

- [x] `gem_census/` scripts: `run.py` / `run_active.py` (thin ctypes wrappers around
      `OptimizeBuild.run`), `unmapped_stats.lua` (support side) and `unmapped_active.lua` (active
      side: walks `data.gems` grantedEffects, counts statSet `stats` + non-zero `constantStats`
      absent from `statMap`, `skillStatMap` and `skillStatNoCalc`). Rebuilt 2026-12-04; baselines
      reproduce. (`classify.py` not rebuilt — the classification doc it fed is gone.)
- [x] `optimizer-test/reload-check/`: rebuilt 2026-12-04 around the repo's checked-in builds
      (`src/Builds/Lightning Arrow Deadeye (rares).xml` / `(uniques).xml`); `baseline.txt` holds a
      sorted dump of every scalar numeric field of `calcsTab.mainOutput` (+ Life/Mana/ES). The old
      Comet / Ice Shot / Freezing Salvo fixtures and their reference values are gone with the
      incident; the new baseline is the reference from here on. Gotcha fixed during the rebuild:
      `arg` values are wiped by HeadlessWrapper boot (capture them before the dofile), and the dump
      must sort keys (`pairs` order is not stable across runs).
- [x] Regenerate census baselines: **427 active unmapped**, **304 support unmapped** (after commits
      `64206636c` and `4e10a8748`).
- [x] `classification_remaining.md` regenerated 2026-12-04 (`gem_census/classify.py` rebuilt):
      726 remaining stats (423 active + 303 support) classified into 48 families — adjudicated
      dead-ends vs the no-engine-channel long tail (511 stats, each would need a new engine
      mechanic model).

### 2. Continue gem-stat wiring (Phase 2, ongoing)

Current gap: **402 active + 263 support** unmapped stats (re-measured 2026-12-08 window-12 A4 closure;
census logs `gem_census/census_*_window12.log`. A4 NoCalc'd 4 caltrops-family stats — 3 active + 1
support carrier — 405/264 → 402/263, zero additions. Previously 405/264 re-measured 2026-12-08
after NoCalc wave 7; census logs `gem_census/census_*_wave7.log`. Wave 7 (`87781a1e4`) NoCalc'd 16 Timing-family stats —
406/280 → 405/264 (`base_combo_stacks_decay_delay_ms` is a dual carrier). Previously 406/280
re-measured 2026-12-08 post-fissure-wiring (census logs `gem_census/census_*_postfissure.log`);
A1 fissure channel wired 9 carrier stats / 10 rows —
411/285 → 406/280; the 2 molten_crash_* fissure stats wired defensively have no carriers in the scanned gem set.
Previously 411/285 measured 2026-12-08 on HEAD b87858156 (`gem_census/census_*_run_d15.log`, review bucket 490),
2026-12-06 on clean HEAD 424/303,
minus the stats wired below — window-14 batch took 419/300 → 418/298, see below; post-sweep, all suffix analogues triaged).
Method that is working: for each census stat,
check whether an existing engine channel already consumes the equivalent mod (suffix-analogy sweep
against `SkillStatMap.lua` + `grep` of `Modules/` for the mod var). Wired so far this phase:
MetaSpellTotem charge-consumption stats (`3a696928f`), main-hand weapon range (reverted, inert),
glory-per-ailment for SpearOfSolaris/AncestralCry (`0615c4cdc` + consumer fix `3daad5a19`),
Second Wind cooldown uses (`64206636c`), Crazed Minions revived-recently damage (`4e10a8748`),
Elemental Armament per-ailment damage (`647cfaa1e`), gain-as/convert family (`f25dcd541`),
skill resource-consumption conditions — Firestorm Fire Infusion, Cluster Grenade Heat, Profanity
Corpse, Fist of Kalguur Runic Boost — plus Briarpatch thorns re-flag (2026-12-06, see below).

**Long-tail triage (2026-12-06, post resource-condition commit)**: re-measured census 419 active /
300 support; re-triaged the active long tail against existing engine channels. Verdict: **no cheap
wiring remains** — every surviving family needs a full mechanic model (standing decision permits
building these, ≥5 channels per dedicated window): combo stacks (~8 stats, Mantra/Vruun supports —
no stack counter), Incinerate fuel (3 stats — no fuel resource), exposure compounding (2 stats,
FrostBomb — engine has flat `ExtraExposure`/`ExtraFireExposure` but compounding-with-cap is a
different model; mapping to the flat mod would be semantically wrong), verisium infusion (2 stats —
resource model, no gated-stat consumer), charge-gain-on-condition (~6 support stats — no
condition→charge channel), corpse conservation / warcry echo / projectile-override families.
Already-adjudicated dead ends confirmed untouched: maim/hinder/intimidate on-hit (informational
only, window-8 verdict — no consumed stat), maim negation flags (nothing to gate). Next window
should pick 5+ mechanic-model families from this list as a batch, not drip-feed them.

**Window-14 batch (2026-12-06, "pick them")**: of the five candidate families, one (combo stacks) is
wired and four are adjudicated (charge-gain reverted after a regression; exposure / incinerate / verisium
no-honest-consumer — documented, not half-wired).
- **Combo stacks — WIRED (3 stats).** `active_skill_required_number_of_combo_stacks` (Mantra of
  Destruction) and `support_combo_finisher_required_number_of_combo_stacks` (Combo Finisher) → new
  `RequiredComboStacks` channel, consumed by a gate in CalcActiveSkill: when the configured combo count
  (`Multiplier:ComboStacks`, ConfigOptions "Combo:") is below the requirement the skill is disabled with
  "Requires N Combo stacks to use" — same source the per-combo Multipliers read. `area_of_effect_+%_per_combo_stack`
  (Vruun's Inevitability) → AreaOfEffect INC on the existing `Multiplier:ComboStacks`/`ComboStacksMax`
  channel (6% × stacks, capped at the 10-stack maximum). Spec: TestComboStacks (3 tests).
  ponytail: the stack count is static config, not a gain/decay model; upgrade path = a combo acquisition
  approximation like approxCharges.
- **Charge-gain-on-condition — REVERTED this window, documented (2 stats + a pipeline read).** I mapped
  `chance_to_gain_1_more_random_charge_%` (Charge Profusion II) → `AdditionalChargeChance` and
  `charge_skip_consume_chance_%` (Perpetual Charge) → `ChargeNotRemovedChance`, and extended approxCharges
  (CalcPerform) to also read the main skill's skillModList. That read **double-counts**: skillModList overlaps
  the player modDB, so a global/config-sourced term (e.g. the custom "Skills have 10% chance to not remove
  Charges" mod) is counted by both reads — TestCharges caught it (per-use 0.2976 vs the correct 0.2645). The
  family is also unobservable end-to-end: PoE2 gem data has no charge-on-hit/kill/crit gain stat (gain is
  event-driven — armour break, heavy stun, perfect timing, combo spend — none mapped yet), so the pipeline's
  gain stays 0 and the bonus has nothing to scale. Reverted both mappings and the pipeline read; the real
  charge-gain model is the gain-side event channels, which need their own rate model (a dedicated batch). The
  two bonus stats stay unmapped (back in the support census).
- **Exposure compounding — NO honest consumer (2 stats, documented).** FrostBomb's
  `active_skill_all_elemental_exposure_compounding_magnitude(+_cap)` is a per-pulse stacking model with a
  cap; the engine has only flat `ExtraExposure`/`Extra<element>Exposure` (single application, summed at
  CalcPerform exposure loop). Mapping compounding to the flat mod would be a semantic error, and PoB applies
  exposure statically (no pulse loop) — a compounding model needs a pulse/refresh model first.
- **Incinerate fuel — NO honest consumer (3 stats, documented).** `incinerate_fuel_gain_per_mana_spent` /
  `_maximum_fuel` / `_minimum_fuel_to_use` (+ the stage stats) are a cross-skill mana→fuel resource; the
  engine has no fuel resource, and the per-stage damage constant is 0 (stages affect sustain/cast-time only).
  The Snipe precedent (`Multiplier:SnipeStage`) models per-cast stages within one skill, not a mana-fed fuel pool.
- **Verisium infusion — NO honest consumer (2 stats, documented).** Skyfall consumes a Verisium Infusion to
  raise the minion count (`verisium_comet_number_of_minions_to_create` etc.); the engine has no per-cast
  minion-count channel. The stats exist only in `src/Data/Skills/other.lua`; grep found no consumer.
- Census delta exactly the wired stats: 419/300 → **418 active / 298 support** (−1 active Mantra stat;
  −2 support: Combo Finisher, Vruun AoE). The reverted charge stats are back in the support census. Reload-check FAILURES 0.

**Window-15 triage (2026-12-06): census gem-stat long-tail exhausted for clean wiring.** Continued
from window-14's "pick them"; investigated the three surviving census families end-to-end before
building anything. Verdict — none has a clean combo-style consumer; all need full mechanic models:

- **Corpse family** — window-12 already mapped the clean parts (`skill_consume_up_to_X_corpses_on_use`
  → `ConsumesCorpse` flag; `support_chaos_damage_+%_final_if_corpse_consumed_on_use` → `ChaosDamage`
  MORE under `Condition:CorpseConsumed`). The survivors — `base_chance_to_not_consume_corpse_%`
  (Corpse Conservation), `support_chaos_damage_+%_final_per_corpse_consumed_on_use` (Profanity II),
  `support_grants_X_life/mana_flask_charges_on_using_corpse` (Gorge), and
  `skill_consume_corpse_within_X_units_on_use` — need a **dynamic corpse-consumption model**; the
  engine's `CorpseConsumedRecently` is a config count (user-set), not a per-cast counter, so "per
  corpse consumed on use" has nothing to scale (window-12's existing note: "no corpse counter in the
  engine"). Needs model.
- **Warcry-echo (EchoingCry)** — `base_warcry_echo_X_times`, `warcry_echo_area_of_effect_+%_final_per_repeat`,
  `support_echoing_cry_warcry_monster_power_+%_final`. **No warcry echo/repeat channel exists** (the
  echo channels at `SkillStatMap:448-454` are spell-echo). Needs a warcry-repeat model.
- **Projectile-override** — the projectile-count model exists (`CalcOffence:1500` sums `ProjectileCount`
  + `2*TwoAdditionalProjectilesChance/100` + `SurpassingProjectileChance/100` + `BounceCount`). But the
  signature unmapped stats are behavioural: Wildshards `chance_to_fire_8_additional_projectiles_in_nova`
  (nova spread — no nova model), Alignment direction-matching damage (no direction condition),
  Gambleshot random fork/chain/pierce, ExplosiveGrenade bounce, Fluke randomised speed, SpectralVolley.
  These need new channels + nova/direction models, not clean mappings.

**Conclusion**: consistent with windows 13-14, the census is exhausted for honest channel mapping.
The remaining work is full mechanic models (corpse counter, warcry-echo repeat, projectile-nova/
direction) — each design-heavy and prone to the semantically-wrong approximations window-14
documented. **No channels wired this window (census delta 0)**; the value is the adjudication +
not re-investigating these families. Next real step needs a direction call: build a specific
mechanic model, or move to the §3 backlog (optimizer perf, Leech/flask overflow, Mirage design call,
Phase 6 calibration).

**Window-A3 corpse counter (2026-12-06): Profanity II per-corpse scaling wired.** The window-15
premise ("no corpse counter in the engine") was stale: `Multiplier:CorpseConsumedRecently` is an
existing user-set count (config "# of Corpses Consumed Recently") that Offering duration already
scales by (`SkillStatMap:926`, limit 4) — the same approximation class as ComboStacks. Wired:
`skill_consume_up_to_X_corpses_on_use` also stores `Multiplier:CorpseConsumedMax` (mirrors
ComboStacksMax), and `support_chaos_damage_+%_final_per_corpse_consumed_on_use` → `ChaosDamage`
MORE × CorpseConsumedRecently, `limitVar`-capped by the gem's consume limit (5 × min(count, 10)).
Spec: TestSkillResourceConditions 7/0/0/0 (3 corpses → 15, 12 → capped 50). ponytail: the count is
a config approximation, not a per-cast corpse simulation; upgrade path = corpse generation/
consumption model. Survivors re-triaged: **Gorge** (`support_grants_X_life/mana_flask_charges_on_
using_corpse`) — the engine's flask-charge-gen channels (`LifeFlaskChargesGenerated` etc.,
ItemsTab-consumed) are charges-per-second; flat-mapping 10-per-use would lie about units, needs the
flask charge-generation event-rate model (the upgrade path the approxFlaskUptime tooltip already
names) — same gain-side event prerequisite as the charge family. **Corpse Conservation**
(`base_chance_to_not_consume_corpse_%`) — generation-side probability, no consumption loop to
scale, DEAD. `skill_consume_corpse_within_X_units_on_use` — no corpse-position model, DEAD.
**Feast of Flesh** (`feast_of_flesh_recover_X_life/mana_per_corpse_consumed`) — per-use recovery
event vs the engine's rate-based recovery; deferred with Gorge. `volatile_dead/wyvern_devour`
consume counts, `spread_contagion_base_radius_when_using_corpse`, `infernal_cry...per_corpse_power`
— each needs its own model, no shared consumer. Census delta: support 303 → 297 (−1 this window;
−5 stale window-12/14/16 mappings never reflected in the snapshot; snapshot refreshed).
Reload-check FAILURES 0.

**Window-A1 combo acquisition (2026-12-06): Practiced Combo's extra gain chance wired.**
`additional_combo_gain_chance_%` → new `ComboGainChanceInc` channel; CalcActiveSkill converts it
skill-side: a derived `Multiplier:ComboStacks` BASE = floor(configured count × chance/100) stacks on
the configured count for the per-stack Multipliers' view, the requirement gate keeps reading the raw
configured count, and the cap comes free via each tag's limitVar (ComboStacksMax). ponytail: assumes
the configured count is the gain-limited equilibrium; upgrade path = a real combo acquisition model
like approxCharges. Remaining combo family stays dead without that model:
`base_combo_stacks_decay_delay_ms` (no decay/timing model; NoCalc'd wave 7, display-only), `repeat_last_step_of_combo_attack`
(Crescendo II, no repeat model), `chance_%_to_gain_power_charges_per_combo_spent` (Ailith Lineage —
needs combo-spend AND charge-gain event models, the task-A2 family),
`combo_only_stacks_from_hits_with_weapon_restriction` (no gain model). Spec: TestComboStacks
4/0/0/0 (3 stacks → effective 4 = 24% AoE; 10 stacks → capped at 10 = 60%). Census delta: support
297 → 296 (−1, this stat; snapshot refreshed). Reload-check FAILURES 0.

**Window-A2 charge bonus reads (2026-12-06): Charge Profusion II + Perpetual Charge wired.**
`chance_to_gain_1_more_random_charge_%` → `AdditionalChargeChance` (already a channel; ponytail: the
random-type variant counts in full for each type, like the any-type stat) and `charge_skip_consume_chance_%`
→ `ChargeNotRemovedChance` (already read in approxCharges). The two SkillStatMap mappings are inert
alone: the gem-sourced mods live on skillModList whose parent IS the player modDB (window-14 lesson —
never sum both), so approxCharges now reads its bonus stats once from `bonusDB = skill and
skill.skillModList or modDB` (perGain, removing, crit-share breakdown). Test discovery: a *disabled*
skill merges no support mods at all (Cull the Weak needs a Spear), and the harness's setup() appends
its own " 20/0 1" to the skill argument — gem-group tests paste socket groups directly. Spec:
TestCharges 12/0/0/0 (0.06/s × perGain 1.45 × 15 s = 1.305; config-sourced + skill-sourced bonuses
each count once; 75% skip-consume raising the per-use find). Census delta: support 296 → 294 (−2,
the two stats; snapshot refreshed). Full suite 1153/0/0/0, reload-check FAILURES 0. Still dead without
gain-side event models: Cull the Weak's on-kill grant and the armour-break/heavy-stun/perfect-timing
charge probabilities (the bonus stats now have a consumer, but gem-only gain stays 0).

**Window-A4 warcry echo (2026-12-06): Echoing Cry wired into the existing repeat machinery.**
`base_warcry_echo_X_times` → `RepeatCount` (tagged `SkillType.Warcry` — the repeat gate in
CalcOffence `repeatSkillTypesCheck` now admits Warcry because the only Warcry RepeatCount source is
this tagged mod) and `warcry_echo_area_of_effect_+%_final_per_repeat` →
`RepeatPerRepeatAreaOfEffect` (INC; consumed under `repeatMode` in the Repeats block, average mode
halves it). Test: Infernal Cry + Echoing Cry → Repeats 3 and average AoE net-equal (per-repeat
+100% × the support's −50% MORE = 2 × 0.5 = 1 — only true with both channels; TestSeals 5/0/0/0).
**Dead, do-not-re-explore:** `support_echoing_cry_warcry_monster_power_+%_final` — WarcryPower is a
player-level stat read from the player modDB (CalcPerform:1770, CalcOffence:3528); skill-side
support mods never reach it (only GlobalEffect *flags* propagate, numeric mods don't), so a
skill-sourced INC has no consumer path without a new propagation model. Also left: the echo delay
(`warcry_echo_delay_ms_from_support`, display-only via SkillStatNoCalc) and
`skill_unusable_until_moved_X_distance` (movement penalty, no model). Census delta: support
294 → 292 (−2). Full suite + reload-check per §2 log.

**Window-A5 projectile overrides (2026-12-06): adjudicated dead — no clean wiring remains.**
Every projectile stat left in the census is behavioural with no model behind it: nova projection
(Wildshards II/III `..._fire_8_additional_projectiles_in_nova[_per_wildshard_stack]` — no nova
model), direction-matching (Alignment II/III — no direction/aiming state anywhere in CalcOffence),
random fork/chain/pierce (Gambleshot), speed randomisation (Fluke II), fork-from-frozen chance
(FreezeFork — a ForkCount model exists at CalcOffence:1533 but there is no fork-*chance* channel
anywhere), knockback-distance weakness (PunchThrough), spectral-volley conditionals. Greps for
`chance_to_fork`/`ForkChance`/nova/`Direction` in SkillStatMap + Modules return nothing. Verdict:
these need dedicated behavioural models (nova projection, direction condition, stochastic fork),
not stat mappings — closed as a family, do not re-investigate without a user direction call.

- [x] Suffix-analogy sweep FINISHED 2026-12-04 (`gem_census/suffix_match.py`, both sides):
      30 support + 40 active analogue candidates, every one triaged. Wired from the sweep:
      Elemental Armament per-ailment damage (`647cfaa1e` — see §2 commits) and the gain-as/convert
      family (`f25dcd541`: wyvern_devour ×2 → DamageGainAsLightning, walking_calamity →
      DamageGainAsFire, shearing_bolts → SkillPhysicalDamageConvertToCold, consumer verified at
      CalcOffence.lua:79 `processDamageConversion`). Also verified live during the sweep:
      `SkillPhysicalDamageConvertToCold` has a consumer (not an inert wiring).
- [ ] Families confirmed dead (do not re-explore): ChainFrom/cursed-chain, Pierce+Shock,
      AnimationCancel/Lockout, Heat/ConsumedHeat, GroundEffect area-per-second, WardSpent/Ward→Glory,
      guard stats, poise, warcry minimum benefit, toxic domain, minions-ignite, knockback family
      (unit conversion guesswork), ballistic bounce (no BounceCount consumer), energy regenerated
      (reverted, inert), stun-immunity flags (semantics risk), ShieldCharge movement, oil movement,
      marks-per-type, StormLance spears, projectile range, usage-condition gating.
      Reversed 2026-12-06 for the resource-spend subset: Heat/ConsumedHeat and the
      consumed-on-use condition gating (Fire Infusion / Heat / Corpse / Runic Boost) are now
      wired with an explicit availability assumption — PoB models no resource stack or cap, so
      the spend is assumed available whenever the gem is socketed (ponytail comment in
      CalcActiveSkill.lua; upgrade path = per-resource generation/consumption model).
      Added 2026-12-04 (sweep triage, each with evidence): Knights-legacy heavy-stun threshold
      (poise is enemy-only; no player defensive channel), Abiding Hex curse duration (no
      consumption-on-use model), Dual-Cascade aftershock damage/area/speed (aftershocks = flat
      DpsMultiplier, no per-aftershock channel), randomise family (deterministic engine), pin
      duration/damage (no pin channel), corrupting-cry life-cost-per-trigger, uhtred/djinn
      per-recent-skill counters, shocking-rift trigger, ward remnants (no WardGainPerRemnant),
      tornado family (quality-scaled values; incomplete engine model), shield-wall maximum life
      (IceCrystalLifeBase gated on SkillType.IceCrystal; Shield Wall is Wall-only), dash range,
      charges-per-action, curse level restriction, channel lock/cancel — all confirmed to have no
      engine channel by grep.
- [ ] Borderline lists in the (lost) classification doc survive in memory: immunity flags (A),
      calc-path overrides (B), timing-ms family (C) — all adjudicated report-only or NoCalc; only
      re-open if a per-skill immunity / projectile-range model is ever built.
      **(C) FINALIZED 2026-12-08 (NoCalc wave 7, `87781a1e4`)**: the census Timing family (23 stats)
      split per the wave-4/6 precedent — the 16 pure timing/duration stats moved to
      `SkillStatNoCalc.lua` (Last Gasp, Arcane Surge, Withered, Jagged Ground, Shocking Leap,
      Spectral Arrows x2, Stunning Magic, Thrill of the Kill, Mothers' Declaration, Hide of Helbrym,
      Rip, Chilling Ice ground, daze-on-crit, remnant delay, combo-stacks decay); the 7 number-changing
      names stay as genuine unmapped gaps (armour-break-over-poison-duration, curse-pacify, evasion
      per-attack-time, life-recovery cooldown, electric-spit charge consume, offerings power-charge
      generation, support_consume_power_charge curse duration). Verification: TestGemStats/TestSkills/
      TestAttacks 122/0/0/0 (incl. the no-calc invariant), reload-check both fixtures bit-identical,
      census delta exactly the 16 (support 280→264, active 406→405).
- [ ] `frozen_locus_crystal_display_stat` stays EXCLUDED from SkillStatNoCalc (standing user
      decision); never NoCalc a stat referenced by a `ponytail` comment.

### 3. Mechanic models named in this plan, still open

- [x] Player-side slow model ("Slowing Potency of Debuffs on You" — top ranked cluster, score 130)
      — DONE 2026-12-04, commit `784d93272` (SlowOnYou/SlowPotency; see "Closed: player-side slow
      model" section). Sprint-interaction with the Nov-2026 "unaffected by slows while Sprinting" row
      verified safe.
- [x] Offering damage/revival timing model ("Offerings cannot be damaged if they have been created
      Recently", score 62.5) — INVESTIGATED 2026-12-04: **DEAD END, no consumer**. The line is passive
      tree node 41033 "Utmost Offering". Engine offerings (Bone/Pain/Soul Offering) are modelled only
      as BUFFS — `buffNotPlayer`/`buffMinions` who-the-buff-applies toggles (ModParser:3349/3361,
      CalcActiveSkill:1126-1127) — never as damageable entities: no bone-spike HP/shield/damage-taken/
      "created Recently" model exists, and `bone_offering_damage_taken_+%_final[_after_shield_loss]`
      have zero calc consumers (grep: skill-data + descriptions only). Wiring the line would require a
      whole new offering-entity survivability mechanic for a number the engine computes nowhere.
      Do not re-explore.
- [ ] Mirage Archer / Trail of Caltrops / Briarpatch approximations (dodge-roll input pattern).
- [~] Elemental Sundering consume model — INVESTIGATED 2026-12-04: **no calc consumer**. The skill
      (`ElementalSunderingPlayer`, act_dex.lua:1652) carries `SkillConsumesFreeze/Ignite/Shock`
      types, but grep finds zero consume/explosion handling in CalcActiveSkill/CalcOffence/CalcPerform:
      the per-ailment explosion is computed nowhere. Wiring it needs a new "ailments on nearby
      enemies" count + explosion-damage mechanic (design decision, new architecture). Do not
      partially wire.
- [~] Ballista totem-damage model — INVESTIGATED 2026-12-04: **placement/limit channels exist,
      damage side does not**. CalcOffence.lua:1964-1990 handles `BallistaPlacementTime`,
      `ActiveBallistaLimit`, totem life/ES/block/armour for ballistae. But the bolt DAMAGE is still
      calculated as the player's skill, and `support_grenade_ballista_damage_+%_final` (act_str.lua:
      14307) has zero consumers in Modules/SkillStatMap. A correct model needs a totem-actor damage
      pipeline (new architecture). Documented, not implemented.
- [~] Leech and flask overflow; Guard from sacrificed life; life-flask-based Guard.
      Guard from sacrificed life DONE 2026-12-05: the dodge-roll rune line (SoulCore, ModRunes boots,
      "Sacrifice 10% of maximum Life to gain that much Guard when you Dodge Roll") misparsed to a flat
      Life BASE via the generic "N% of maximum life" formList rule; now an explicit Guard MAX source
      (PercentStat Life, HaveGuard + UseApproximations, mirroring the savage-hit/missing-ES Guard lines),
      ModParser.lua next to the other Guard patterns; spec in TestDefenceMechanics (10% of Life with
      approximations, nil without). No ModCache literal existed for the line.
      Life-flask-based Guard: the pattern already existed ("Excess Life Recovery added as Guard" →
      Guard MAX x LifeFlaskRecovery, approximations-gated, full-Life excess assumption noted in code);
      this window added the missing spec coverage (Ultimate Life Flask → sharedGuardAbsorb = lifeTotal).
      Sibling misparse found, NOT fixed: "Sacrifice N% of maximum Life to gain that much Energy Shield
      when you Cast a Spell" (item line, ModItemExclusive) still parses as SkillName "Sacrifice" +
      Life BASE — a per-cast sacrifice-for-ES event channel would be new architecture; do not partially
      wire. Leech and flask overflow remain open (leech itself is modelled at the engine's rate in the
      recovery term; "overflow" has no consumer identified).
- [~] ES recharge / mana / runic ward / flask in the survivability score's recovery term.
  ES/Life recharge DONE (window 7): new `approxESRechargeUptime` count option (approximations-gated,
  default 0 = excluded) feeds `recoveryRate`, which counts `LifeRecharge`/`EnergyShieldRecharge`
  at the configured share (`ESRechargeUptimeShare` BASE / 100); `spec/System/TestESRechargeUptime_spec.lua`
  3/3. Runic ward DONE (window 7, same batch): `recoveryRate` adds `output.WardRegenRecovery`
  (deterministic resource-loop output — Ward is in the CalcDefence resource list, so no
  approximation gate is needed; zero for builds without ward, reload-verified) and the
  `Survivability` pool adds `output.Ward`; `spec/System/TestWardRecovery_spec.lua` 2/2.
  Flask recovery DONE (window 8): new `approxFlaskUptime` count option (approximations-gated,
  default 0 = excluded) feeds `FlaskUptimeShare` BASE; `recoveryRate` scales the flask exclusion
  by `(1 - share)`, so the optimizer counts flask recovery at an assumed uptime. A grounded
  charge-uptime model is NOT derivable — flask base data (`Data/Bases/flask.lua`) carries
  `duration`/`chargesUsed`/`chargesMax` but no base charges-per-second (generation is
  modifier-only), so the share is a configured assumption, not computed; `calcLib.approxUptime`
  (`1 - exp(-rate x duration)`) is the upgrade path once charge generation is modelled.
  `spec/System/TestFlaskUptime_spec.lua` 4/4, reload-check FAILURES 0. Commit `b1d90841c`.
  Mana remains (not a survivability pool — deliberately excluded).
- [ ] Optimizer perf follow-ups: per-candidate stat-total delta (the only lever with a measured
      multi-% ceiling). Context item mods for non-weapon slots: MEASURED 2026-12-06 at ~1% of the
      run, not ~6% — closed, see the Window-B1 paragraph above. Context skill mod lists for shared
      groups: unverified, same skepticism applies.
- [ ] Phase 6 in-game measurement of approximation defaults (kill rate, enemies nearby, uptime).

### Known red specs — all FIXED (Rolling Slam B1, recovery re-derivation, OptimizerTab harness) (updated 2026-12-05)

Several specs were red at the pre-window-10 tip (`8167bda69`) and stayed red through the upstream merge —
pre-existing, NOT caused by window-10/11 work. They are INDEPENDENT issues. **Status 2026-12-05 (window-11):
ALL FIXED** — issue 1 (Rolling Slam 0 DPS) via the B1 statSet-umbrella summation; issue 2 (recovery/
survivability mismatch) by adding the runic-ward term to the test's re-derivation; and the four
`TestOptimizerTab` errors by installing the `LaunchSubScript` mock on `_G` and ignoring leaked popups.

**1. `TestRecentlyConsumed_spec.lua @57` — Rolling Slam computed TotalDPS = 0. FIXED via B1 (2026-12-05).**
The failing assert was `base > 0` (line 62): a Rolling Slam + Felled Greatclub build had zero DPS, so
the aftershock-doubling ratio was never evaluated. Root cause (fully mapped):
- Upstream DLL update `601768bd1` ("Update DLLs to SimpleGraphic-v2.5.6", #2586 — an ancestor of
  `8167bda69`) added `RollingSlamPlayer` (act_str.lua:16108+) with three statSets: [1] "Rolling Slam"
  (an umbrella carrying `base_deal_no_damage`), [2] "First Slam", [3] "Second Slam" (the damage sets).
- `base_deal_no_damage` → `flag("DealNoDamage")` (SkillStatMap:1781) → CalcOffence:2474
  `canDeal[damageType] = not skillModList:Flag(skillCfg, "DealNo"..damageType, "DealNoDamage")`
  suppressed every damage type.
- The calc computed `statSets[activeEffect.statSetCalcs.index]` (CalcActiveSkill:169), default index 1
  → the no-damage umbrella → TotalDPS = 0.
- `base_deal_no_damage` is widespread (193 occurrences across 7 skill-data files); 19 skills pair a
  no-damage statSet[1] umbrella with damaging sibling set(s), and every one computed 0 DPS.
- Verified NOT at fault: the "Slam Skills you use yourself cause an additional Aftershock" parse
  (ModParser:2348, ModCache literal 9284, probe Sum=100) and the aftershock consumer block
  (CalcOffence:4161-4177 — Rolling Slam's statSet labels contain no "Aftershock").
- **Fix (B1, user-chosen):** `calcLib.mergeSkillInstanceMods` (CalcActiveSkill.lua) now detects a selected
  statSet that is a no-damage umbrella (`statSetDealsNoDamage`) and, when damaging sibling sets exist,
  sums all of them and skips the umbrella so its `DealNoDamage` flag cannot suppress the result. Utility
  skills (umbrella with no damaging set) fall through unchanged. Pinned by
  `spec/System/TestStatSetUmbrella_spec.lua` (Rolling Slam > 0; Discipline aura stays 0).
- **ponytail / calibration:** damaging sets merge wholesale, so shared `constantStats` (e.g.
  `total_attack_time_+_ms`) aggregate across sets, and Elemental Sundering's conditional explosions sum
  as the max-ailments case. Attack-time aggregation is uncalibrated — verify against in-game behaviour
  (Phase 6). Upgrade path: data-level combine markers upstream (option C).

**2. `TestBuildOptimizer_spec.lua @216` — recovery-over-horizon survivability mismatch. FIXED (2026-12-05).**
"counts recovery over the horizon into the survivability score, and not at all at 0": the failing assert
(:255) compared the test's hand-rolled survivability re-derivation against `optimizer.Survivability(output,
4, env)` — divergence beyond the 1e-6 relative tolerance. UNRELATED to Rolling Slam / aftershocks.
- **Root cause (probed, not guessed):** the engine's recovery-rate composition gained the window-7 runic-ward
terms (`WardRegenRecovery` added to the rate, `Ward` added to the recovery pool), but the test's re-derivation
predated them. A probe on the Stormweaver/Spark fixture showed HAND rate 105 vs ENGINE 174.2 — the exact 69.2
gap was `WardRegenRecovery`, and the engine pool also carried `Ward` (1383). The ES-recharge and flask-uptime
shares are approximation-gated and default to 0 in this fixture, so they contributed nothing.
- **Fix:** the re-derivation now adds `(output.WardRegenRecovery or 0)` to the rate and `(output.Ward or 0)`
to the pool, with a comment noting the gated shares default to 0 here. Full `TestBuildOptimizer` spec green
(25/0/0).

**3. `TestOptimizerTab_spec.lua` @51/93/113/127 — four errors. FIXED (2026-12-05).**
The `start()` helper mocks `LaunchSubScript` to capture the optimizer launch, but the spec runs in a sandboxed
environment where a bare `LaunchSubScript = ...` writes to the sandbox, not the real global table that
`OptimizerTab:Launch()` reads — so the mock never ran, the empty `_SimpleGraphic.def.lua` stub returned nil,
and the job failed "could not be started" (standalone) or tripped the popup check (suite, where a popup leaked
by an earlier spec sat at `popups[1]`). Two fixes: the mock is installed on `_G.LaunchSubScript` (commented so
it isn't "cleaned" back to a bare assignment), and the post-Start popup check only clicks a top popup that
actually has a `confirm` control. Spec green: 5/0/0.

Also fixed in earlier windows: `TestMainHandWeaponRange_spec @15` went red when `a9fbd8c02`
re-wired the recorded-inert `main_hand_weapon_range_+` stat; reverted in `8b5cb4670` (spec pins the
unmapped state, MEMORY.md records all 9 carriers as projectile spears with no melee consumer).

---

## ModCache wrong-shape sweep triage (window 8)

`src/Data/ModCache.lua` holds 552 entries whose parse left a discarded trailing "extra"
clause (the generic patterns grabbed part of a line and dropped the rest). Enumerated with
`AIProgressFolder/PathOfBuilding-PoE2/sweep_cache_extras.py` → 398 distinct extra shapes,
grouped into ~35 families. Two structural facts first:

1. **Ranged `(N-M)%` cache keys are generated-cache artifacts, not runtime misparses.** The
   runtime item parser calls `parseMod(itemLib.applyRange(line, ...))` (Item.lua:1239) — it
   queries the *range-collapsed* line, never the raw `(N-M)%` key. Those keys exist only because
   the cache was pre-generated from raw affix lines. A `nil` mods list on a ranged key is
   therefore NOT a production bug (the gem-census tooling that surfaced them parses raw lines).
2. **Fixed-value misparses are the real production issues** (applyRange is identity on a fixed
   value, so cache key == runtime query key). These are the entries below that carry a live or
   inert wrong-shape mod.

### Per-family verdicts

**No engine channel — document, out of scope** (no consumer exists to wire onto):
- Quantity of Gold Dropped (8) — no gold/loot model.
- Quantity / Rarity of Fish Caught (3 + 3) — no fishing model.
- Experience gain (4) — no XP model.
- Rarity-of-Items-found suppression (5) + Rarity dropped by Crit kills (3) — no loot/rarity
  model (confirms the crit-kill-rarity dead end already on the confirmed list).
- Puppet Master stacks / Surpassing Chance (4 + 2) — no Puppet Master channel.
- Pin duration (3) — confirmed dead end (pin duration/damage).

**Informational — chance stats gate user-asserted check-options; no calc channel needed:**
- Chance to Maim / Hinder / Intimidate on Hit (9 + 3 + 3). The engine's model for on-hit
  debuff *chance* is informational: the effect is asserted by the existing check-options
  `conditionEnemyMaimed` / `conditionEnemyHindered` / `conditionEnemyIntimidated`
  (ConfigOptions.lua:1919/1922/2077), which apply `Condition:Maimed/Hindered/Intimidated` to
  the enemy. There is no per-hit simulation (snapshot engine), and no `MaimChance`/`HinderChance`/
  `IntimidateChance` stat is consumed anywhere — adding one would be display-only boilerplate.
  The lines currently cache to an empty `{}` + extra (inert). Leave inert; the effect channel
  (the check-options) already works.
- "Global chance to Blind Enemies on Hit" (3) — caches to a correct `BlindChance` BASE mod with
  cosmetic leftover extra; no action.

**Already working — no action (verified window 8):**
- Magnitudes of Non-Curse Auras (5). Fixed-value lines already parse to `Magnitude INC` via
  the `"magnitudes"` keyword (ModParser:953), consumed at CalcOffence.lua:1590/6284
  (`AuraEffectMod = AuraEffect x Magnitude`). The `(N-M)%` nil entries are generated-cache
  artifacts (runtime queries the applyRange-collapsed line, which parses). The dropped
  "of Non-Curse Auras" restriction is not an explicit condition, but CalcOffence.lua:1590 is
  already gated on `SkillType.Aura` (curses are not auras), so the common case is covered.
  Note the three surface forms are deliberate: "aura magnitudes" (ModParser:898) → `AuraEffect`,
  standalone "magnitudes" (ModParser:953) → `Magnitude`.

**Needs a design decision — do not partial-wire:**
- ~~% of Life Recovery to Minions (5)~~ **DONE (window 9, task 3):** the live-wrong misparse is
  removed — "Grants N% of Life Recovery to Minions" cached to `MinionModifier { Life BASE N,
  {Hand}Attack }` (flat minion Life); the family (Life-recovery share, both flask-share lines,
  and the allies-redirect variant) is now intercepted as nil, keeping the coverage gap. Minions
  have no recovery model (Life BASE only; flasks-apply-to-minions is a separate full-effect
  path), so a share channel would be inert wiring — the real fix needs a minion/ally recovery
  mechanic (kind 3). 5 stale ModCache literals deleted; spec: TestParserOther.
- ~~Duration of Curses on you (5)~~ **DONE (window 9, task 2):** the live-wrong misparse is
  removed — a whole-line intercept (`.*duration of curses on you.*`) returns nil, so the line
  stays an unreadable coverage gap instead of leaking a generic `Duration INC` into every skill
  duration; 8 stale ModCache literals deleted. A `CurseDurationOnSelf` channel alone would be
  inert wiring: the engine scales curse magnitude on self (`CurseEffectOnSelf`) but has no
  duration model for curses applied to the player (the ExtraCurse/applyToPlayer path sets the
  Cursed condition without any expiry), so the real fix is a player-curse-duration mechanic
  (kind 3) first. **RE-EXAMINED window 11 (A12): closed — no data source grants self-curses
  anywhere in src/Data (parser patterns dormant), the Cursed condition is a dormant boolean, and
  no consumer exists for a duration channel; the intercept is the honest state (see D12 table).
  Spec: TestParserOther (nil for the family, offensive "Curse Skills have N%
  increased Duration" untouched).
- ~~Deflection Rating per N missing Energy Shield (2)~~ **DONE (window 9, task 4), then WIRED
  (window 10, A13):** window 9 removed the live-wrong flat misparse — the line cached to a flat
  `DeflectionRating BASE N` (wrong at full ES, where the true contribution is 0). The snapshot
  pins `EnergyShield = MaximumEnergyShield` (CalcDefence.lua:1470-1471) and
  `conditionLowEnergyShield` only scales recovery caps, not the ES pool, so no missing-ES value
  exists to scale by. Window 9 intercepted the line as nil (gap kept, 3 stale ModCache literals
  deleted). Window 10 (A13) replaces the intercept with the D12-sanctioned approximation, copied
  from the confirmed dodge-roll Guard line (ModParser:5445): a `per (%d+) missing energy shield`
  modTagList pattern wires `DeflectionRating BASE N` + `PerStat EnergyShield div = 2N` +
  `Condition UseApproximations` — half of ES assumed missing (ponytail), so per-50-missing ≈
  floor(ES/100) on the pinned max-ES snapshot. Structural precedent: the runic-ward sibling
  ("per (%d+) maximum runic ward", untouched, regression-asserted). The legacy concatenated
  line (data-gen artifact) keeps its evasion/ES half flagged unread in the remainder. Spec:
  TestParserOther; reload-check FAILURES 0. Upgrade path unchanged: missing ES from the EHP
  simulation (kind 3); Phase 6 calibrates the half-missing guess.

**Live-wrong / no-channel — document:**
- ~~Level of Socketed [Type] Gems (11 total)~~ **DONE (window 9, task 1, commit `0caa77e9b`):**
  a `GemProperty` LIST channel exists (pattern → `applyGemMods` CalcSetup.lua:606 →
  `effect.level` CalcActiveSkill.lua:835); the live-wrong `Str BASE 1` misparse is gone.
- per Equipped Item with a [type] Resistance Modifier (12). Needs an equipped-item-with-
  resistance counter; no such channel.
- per Green / Red Socket (2 + 2). Needs a per-socket-colour counter; no channel (the lines
  cache to a flat value, losing the per-socket multiplier).
- ~~Maces or Sceptres crit (3)~~ **RESOLVED (window 9, task 5): partial-by-design, documented.**
  The mace half already works: "with maces" → `bor(ModFlag.Mace, ModFlag.Hit)` (ModParser:1031),
  and the 3 cache lines (CritChance/CritMultiplier/Speed) carry flags 1048580/1048581. The
  sceptre half has no channel and needs none: Sceptres are catalyst weapons — `weaponTypeInfo`
  (Data.lua:605) has no Sceptre entry, so `getWeaponFlags` returns nil for them by design
  (CalcActiveSkill.lua:321-323), and sceptre-granted skills are minion skills (Skeletal Cleric
  etc.) where crit chance does not apply. The "or Sceptres" remainder keeps the line flagged
  as partially parsed — honest. No code change.
- Armour Break Duration (4). `ArmourBreak` channel exists but no `BreakDuration` channel.
- Dodge Roll distance metres (5). No dodge-roll-distance channel.
- Additional Combo on Hit (4). A Combo channel exists (BuildOptimizer/ConfigOptions); verify
  before wiring.
- ~~Slowing Potency + Movement-Speed-Penalty concat (3)~~ **DONE (window 9, task 7):** the
  three concatenated lines (data generation merged two affixes into one) now split into both
  mods: `SlowPotency INC -N` (existing channel, consumed at CalcDefence.lua:2011 /
  CalcPerform.lua:1420) + `MovementSpeedPenalty INC -M` (existing channel, consumed in
  CalcOffence). The old partial parse leaked the first percentage into `MovementSpeed` (live
  wrong). 3 stale ModCache literals deleted; spec: TestParserOther.
- while affected by Herald of Agony (2). Condition-tagged resistance; needs the skill condition.
- Charm reuse / Elemental Infusion gain / Life-and-Mana-per-Enemy-Hit / additional Projectile
  when Forking per Tribute (3 + 3 + 3 + 6). Each needs its own channel (charm-reuse, infusion,
  per-enemy-hit, Tribute/Fork) — none confirmed present.

### Action taken this window
- Flask recovery in the optimizer recovery term is now a configured uptime share (see §3
  recovery-term item) — commit `b1d90841c`.
- Window 9: socketed gem level channel DONE (task 1, commit `0caa77e9b`); curse-duration-on-you
  misparse removed via nil intercept (task 2, commit `7c3f638f0`); recovery-share families
  intercepted as nil (task 3, commit `945c41cb4`); deflection-per-missing-ES misparse removed
  via nil intercept (task 4, commit `5275b0e01`); Maces-or-Sceptres documented partial-by-design
  (task 5); CritLucky channel verified end-to-end by spec (task 6); slowing-potency concat
  split into both mods (task 7, this commit).
- Window 10: A13 deflection-per-missing-ES WIRED — the window-9 nil intercept is replaced by the
  Guard-style approximation (`per (%d+) missing energy shield` → PerStat EnergyShield div=2N +
  UseApproximations, half-missing guess ponytail'd); spec TestParserOther rewritten (13/13),
  reload-check FAILURES 0.
- Everything else above is documented, not wired: the confirmed-channel families are either
  informational (debuff chances), ambiguous (aura magnitude), or missing their consumer
  channel. Do not re-explore the no-channel families without a new engine mechanic.

## Support-census adjudication (window C1, 2026-12-06)

Every one of the **292 unmapped support-gem stats** (`gem_census/sup_now.txt`) has now been
adjudicated family-by-family. Verdict: **~0 are wireable this window without engine work.**
The census is adjudicated (each stat carries a family + verdict + blocker below), but gem
wiring (roadmap task #1) is *blocked on* engine work (task #3): the remaining stats are almost
entirely sub-mechanics of modelled families that need a new engine model first. Counts below
overlap (a stat can match two buckets); they are order-of-magnitude, not a partition.

### Two architecture findings that govern most verdicts

1. **Support-scope vs modDB-scope mismatch.** A support gem's stats merge into the supported
   skill's `skillModList`, which is `new("ModList"):ModList(actor.modDB)` (CalcActiveSkill.lua:546).
   `ModStore(parent)` reads trace to the parent but **writes are local** (ModStore.lua:65-66, 413,
   422). Player-defensive stats are read from the **player modDB**, e.g. `StunThreshold` at
   CalcDefence.lua:2857-2858 (`modDB:Sum/More`). An untagged support stat therefore never reaches
   a modDB read — wiring one would be inert (the reverted-inert-flag trap). This kills the
   player-defence support stats (e.g. cannot-family defensive flags, most `while_` defensive
   conditionals) unless finding 2 applies.
2. **GlobalEffect buff routing is the one real support→player path.** Mods tagged
   `{ type = "GlobalEffect", effectType, effectName }` are separated out of `skillModList` into
   `activeSkill.buffList` (CalcActiveSkill.lua:1152-1215) and applied through the buff pass
   (Calcs.lua:225-232, "buffs/auras/curses each skill provides"). So a player-affecting support
   stat *can* work — but only if its SkillStatMap entry carries a GlobalEffect tag with a valid
   `effectName` and the buff pass applies it. This is engine work (new effectName + verify apply),
   not a statmap one-liner. The single census stat with a plausible real consumer via this path is
   **`support_steadfast_stun_threshold_+%_final_while_channelling`** (channel `StunThreshold` MORE
   exists — `_%_final` convention is MORE, confirmed at SkillStatMap.lua:762/942; the `Channelling`
   condition is set at CalcPerform.lua:394-396). **Deferred** to engine work, not wired: it needs a
   new buff effectName and buff-pass verification for one stat. Its sibling
   `..._ailment_threshold_...` has no player ailment-threshold channel (only `EnemyAilmentThreshold`,
   aura-limited) → dead regardless.

### Per-family verdicts (292 support stats)

- **Event-driven — ~92** (`trigger_*`, `consume_*`, `*_on_hit/kill/stun/cast/landing/death/cull/
  command/crit/use`, `*_recently`). No event/trigger model for these sources. The engine has
  trigger infra (CalcTriggers.lua) but only for the meta-skill Glory/trigger cases already mapped;
  there is no generic on-X event bus. → **engine family E1**.
- **Entity-based — ~64** (splinter, fissure, jagged/shocked/consecrated/encroaching ground,
  crystal, remnant, pillar, thorn, shard, bolt, fragment, spore, toad, caltrop, hatching, ice
  crystals). No entity-count/spawn model for any of them. → **engine family E2**.
- **Positional / radius / per-unit scaling — ~35** (`*_radius`, `per_totem_in_radius`,
  `per_second`, `distance`, `per_metre`, `per_10_charge`, `per_stack`, `per_5_rage`, `per_ward`,
  `per_different_*_in_last_8_seconds`). No positional or recent-history model. → **engine family
  E3** (recent-skill/recent-command history is a sub-case).
- **Buff-on-event — ~23** (thrill_of_the_kill, stunning_magic, last_gasp, momentum, stacks,
  glory). Gain/refresh gated on an event (kill, heavy stun, undying, distance travelled). → E1/E2.
- **Recovery / cost — ~18.** `recover_%_life_and_mana_per_minute_*` has `LifePerMinute`/
  `ManaPercentPerMinute` channels (CalcOffence.lua:2263-2266) but **no carrier precedent** (no
  SkillStatMap entry feeds them) and the offering-lifetime gate has no offering model (Offering
  cluster is dead) → inert. ~~`sacrifice_%_life_on_skill_use` / `lose_%_of_life...` need a
  %-of-max-life per-use cost carrier → engine mini-task~~ **Corrected in D9**: the channel already
  exists — `<Resource>CostBase` + `PercentStat(stat, percent=1)` is the engine's percent-valued-stat
  convention (recover_%_maximum_life_on_cull precedent; item "cost an additional x% of maximum
  Life/ES/Mana" mods use the same CostBase shape, ModParser:3340/6484/6487). The census stats are
  wired (window D9); Medved's per-5-Rage variant stays deferred (rage is a multiplier, PercentStat
  reads stats).
- **cannot-family — 9.** Adjudicated: `cannot_cause_stun_but_allow_stun_buildup` (Brink ×2) has
  wrong semantics (CalcOffence.lua:5766 zeroes poise buildup on `Cannot<ailment>`, but Brink
  *allows* buildup) and `CannotStun`/`CannotHeavyStun` have **zero real consumers** (inert flags).
  `cannot_inflict_blind/maim/status_ailments/elemental_ailments`, `cannot_consume_impale`, and the
  reload/stationary/surrounded/no-fear/ground cases have no consumer channel. → **dead**.
- **Totem — 12.** Basic totem stats are already modelled (SkillStatMap.lua:2672-2728: TotemLife,
  ActiveTotemLimit, TotemDuration, KeywordFlag.Totem). The census totem stats are all *sub-*
  mechanics with no model: Cirel's per-totem-in-radius (×5, E3), Splintering Totem splinter entity
  (×12, E2), Hardy Totems on-death splinter trigger (E1). → E2/E3/E1.
- **Killing-blow flask charges — ~7** (charm/life/mana `charges_gained_+%_final_from_killing_blow`).
  Already adjudicated dead in window 5b (no killing-blow charge model; FlaskChargesGenerated is
  unconditional BASE, CalcPerform.lua:2186-2192). → **dead** (do not re-explore).
- **Rage — 8** (gain/lose/skip-consume/spend-to-enrage, damage-taken→rage). Rage resource exists
  but all census stats are event-gated gain/loss/skip. → E1.
- **Curse/hex — 7** (pacify state, decaying-hex trigger, reflect-to-self, max curse zones,
  consume-charge→duration, toads-on-ground). No pacify state, no zone entity, no trigger. → dead/E1.
- **Mark — 5** (leech-from-marked-damage-taken ×3, armour-break conversion, avoid-consumption).
  Leech-overflow family is unscoped backlog; conversion/no-consumption have no channel. → dead/E1.
- **Slam/shockwave/aftershock — 11**, **storm — 6**, **chain/fork/pierce — 3**. Aftershock is the
  window-8 no-channel family; storm/chain census stats are positional or A5-dead projectile.
  → dead/E3.
- **Minion — 15**, **ailment-adjacent — ~50** (mostly overlap damage/speed buckets). Minion stats
  are minion-skill-scope (work if the consumer reads skill scope) but the census ones are ignite/
  spirit/recovery shares without a minion recovery/share model. → E1/E2 or minion-recovery model.
- **Randomise — 7** (Fluke higher/lower aoe/damage/speed/recover). No randomisation model. → dead.
- **Seal — 1** (`skill_gain_seal_every_x_hits_blocked`): seal channel exists (15 entries) but gain
  is a hits-blocked event. → E1.
- **Exert — 1** (`chance_for_exerted_attacks_to_not_reduce_count_%`): ExertIncrease is mapped
  (SkillStatMap.lua:2967) but "not reduce count" is a probability gate on the exert-count
  decrement (BattleCry/InfernalExertsCount, CalcBase.lua:12/45) — no gate channel. → E1.
- **Glory — 1** (`support_glory_required_+%_final`): `gloryRequired` is read from `skillData`
  (CalcTriggers.lua:1749), not a mod list — no mod channel to scale it. → **dead**.
- **Withered / Pin duration — dead**: no `Withered` channel, no `PinDuration` channel.

### Engine-work backlog, quantified (roadmap task #3), by stats unblocked

| Family | What to build | Census stats unblocked |
|---|---|---|
| **E1 event/trigger bus** | generic on-hit/kill/stun/use/consume/recently event model (extend CalcTriggers) | ~~≈120+~~ **recalculated in D10: ~15–25 pure-stat stats** — charge-gain slice done D1–D5, entity-gated rest belongs to E2, and most pure-event stats lack an effect channel too. See window D10. |
| **E2 entity model** | spawn/count/expire for splinter, fissure, ground, crystal, remnant, toad, caltrop, shard | ~64 |
| **E3 positional/recent-history** | radius counters (totems/aura/shock in radius), recent-skill/command history | ~35 |
| **E4 support→player routing** | C2's "buffs never reach modDB" claim corrected in D8: the merge exists (CalcPerform:3777); remaining work = map the player-defence support stats | Steadfast stun half wired (D8); AilmentThreshold deferred on calcLib.val zero-base |
| ~~cost carrier~~ | **done in D9** — reuse of `<Resource>CostBase`+`PercentStat`, no new machinery | 3 wired (sacrifice/lose-life); Medved's rage variant deferred |
| (window-14) charge-gain events | charge gain-side event model (prereq for charge bonus stats) | ~10 |

**Conclusion (superseded in D10 — see the window D10 section at the end):** the support census is
fully adjudicated; nothing further can be wired until E1–E4 land. The "~120+ for E1" figure above
is stale: D1–D5 closed the charge-gain slice, and the D10 recalculation puts the remaining E1 bus
at ~15–25 pure-stat stats, most of which lack an effect channel too. The gem-census engine era is
closed at the current scope; the open decisions are the user's (fissure input, pivot, or approve
the low-ROI E1 bus). Do **not** wire inert flags or guess effectNames — the discipline that caught
the reverted inert wirings still holds.

## Active-census adjudication (window C2, 2026-12-06)

**Census tooling verified accurate.** `gem_census/run_active.py` → `unmapped_active.lua` counts a
gem stat unmapped only if it is absent from `statSet.statMap`, `data.skillStatMap`, AND
`data.skillStatNoCalc` (Data.lua:946 loads `data.skillStatMap`). The stored `act_now.txt` was
**stale** (generated 2026-12-04, before the combo/heat/thorns mappings). Regenerated it: the true
active target is **418**, not 423. The 6-stat delta is exactly correct — dropped (since mapped):
`active_skill_required_number_of_combo_stacks` (A1, `064dcbdb8`), `consume_X_heat_on_skill_use`,
`active_skill_all_damage_%_as_fire_if_heat_is_consumed`, `firestorm_damage_+%_if_consumed_fire_infusion`,
`firestorm_secondary_radius_+_if_consumed_fire_infusion`, `thorns_damage_modifiers_apply_to_spell_damage`;
added: `main_hand_weapon_range_+` (known-inert implementation, do not re-explore). Lesson: refresh
the census snapshot before adjudicating — a stale snapshot inflates the target and sends you after
phantom stats.

**Active stats are skill-scoped** (merge into `skillModList`, read via `calcLib.mod(skillModList,
...)`), so the support→modDB scope mismatch of window C1 does **not** apply here. Yet the family
shape is identical to support — event-driven (~72), entity/projectile (~74, the A5 family already
declared dead), cost/charge (~39), cannot (~13), ailment (~29), stack/per-unit (~many). Active-
specific findings from the channel checks:

- **Damage conversion is physical-only.** `PhysicalDamageGainAsCold/Fire/Lightning` BASE exist
  (SkillStatMap.lua:1271-1284) for `active_skill_base_physical_damage_%_to_gain_as_*`. The census
  conversion stats are `all_damage_%_to_gain_as_*` (Wolf LunarBlessing, Mantra ×2) and
  `non_skill_*` (Ancestral Cry, Mana Tempest) — different damage pools with **no channel**. Dead.
- **`SkillMovementSpeed` is a multiplier, not a base.** Mapped from
  `movement_speed_+%_final_while_performing_action` (SkillStatMap.lua:513), consumed as
  `calcLib.mod(skillModList, ...)` (CalcOffence.lua:3401). The census `*_base_movement_speed`
  stats (Shield Charge ×5, Bear Rampage, Twister) are base dash speeds, not +% modifiers — the
  channel shape does not fit. The `*_movement_speed_penalty_+%_while_performing_action` family is
  already mapped (:517-523). No clean win.
- **Exposure channels exist but don't match the census.** `ColdExposureChance`/`LightningExposureChance`
  BASE are mapped (:1946-1953) for exposure-on-hit chance. The census exposure stats are
  `*_exposure_compounding_magnitude` (Frost Bomb — compounding is dead) and
  `exposure_does_not_apply_to_enemies_of_level_higher_than_X` (no enemy-level model). Dead.
- **Charge requirements are skillData reads.** `skill_requires_X_ultimate_charge` (:129) and
  `active_skill_requires_X_glory` (:3493) are `skill(...)` flags with **no consumer** in Calc*
  (grep: ultimate-charge requirement is not gated anywhere). The census `active_skill_requires_X_
  endurance/frenzy/power_charges` (×5) have no gate channel → dead (or engine: a charge-requirement
  gate, low value).
- **Stack/per-unit conversion dominates the rest** (arctic_armour per_stack, toxic_pustule per
  stored_poison, tempest_bell per_ailment, lightning_rod/poison_cloud counts, compounding ignites,
  monster_power stats). → E1/E2/E3, same as support.

**Conclusion:** the active census (418) is adjudicated at family level; it is the same shape as
support — no direct wiring wins, the bottleneck is the E1–E4 engine backlog. Both censuses are now
adjudicated and the snapshots are fresh (support 292 @ 2026-12-06 16:59, active 418 @ 2026-12-06).
Roadmap task #2 (active wiring) is therefore complete-as-adjudication and, like #1, is blocked on
#3. **The single highest-value next increment is engine family E1 (the event/trigger bus, ~120+
stats across both censuses)**, built behind a spec; re-run both censuses against the new channel
afterward. E2 (entity) and E3 (positional/recent-history) follow.

## Engine-work design analysis (window C2, 2026-12-06) — scoping E1 and E4 before building

Before committing a window to E1, the two candidate first increments were scoped against the actual
engine. Findings (all verified by reading the code, not assumed):

**E1 (event bus) is a from-scratch build with no quick win.** The existing `CalcTriggers.lua` is a
*trigger-gem* system (skill A triggers skill B at a simulated rotation rate — `calcMultiSpellRotation
Impact`, `TriggeredDamage` mods), **not** a generic on-event effect bus. The E1 census stats
(`consume_X_on_hit`, `gain_Y_charge_on_block/kill`, `grant_X_charges_against_<type>`,
`consume_frenzy_..._every_x_ms`) need a new event→effect rate-approximation model. No existing hook
to lean on: **parry** exists only as `ParryDebuffMagnitude` (CalcOffence:6473), not a consume→charge
event; **enemy-type conditions** (Normal/Magic/Rare/Unique) have no `Condition` channel (grep: zero
matches in SkillStatMap); **charge-gain** is prerequisite-blocked (window-14: charge gain is
event-driven — armour break / heavy stun / perfect timing / combo spend — none mapped, so a
gain-on-event model has no source to scale). The smallest E1 family (event→charge-gain: Disengage
`consume_parry_debuff_on_hit_to_gain_X_frenzy_charges`, Magma Barrier
`igneous_shield_gain_endurance_charge_on_block`) still needs both the event source **and** the
gain-side model. **Recommended first increment:** build the generic event→effect rate approximation
(event source × per-trigger chance × action rate = event rate → scales effect X, with an uptime
share — the same pattern as the existing trigger-rate / flask-uptime / charge-uptime approximations)
behind ONE spec proving a representative non-charge stat first (e.g. `base_consume_enemy_shock_on_hit`
or a periodic-consume stat), then extend to charge-gain once the gain-side model exists. Do **not**
start with the charge family — it drags in the prerequisite.

**E4 (support→player-defence via GlobalEffect) is deeper than window C1 estimated.** The routing was
traced end to end: a `{ type = "GlobalEffect", effectType = "Buff" }` support mod separates from
`skillModList` into `activeSkill.buffList` (CalcActiveSkill:1152-1215); the apply pass
(CalcPerform:2743-2760) scales `buff.modList` by BuffEffect and `mergeBuff`s it into **`env.buffs`**
(a named-buff store), setting `modDB.conditions["AffectedBy"..name]`. **But player-defence stats are
read from `modDB` directly, not `env.buffs`** — `StunThreshold` is `modDB:Sum("INC", nil,
"StunThreshold")` (CalcDefence:2857) and CalcDefence never reads `env.buffs` (grep: zero matches).
So Steadfast's `support_steadfast_stun_threshold_+%_final_while_channelling` — and every
player-defence support stat — does **not** reach its consumer through the existing buff path. Closing
the gap is engine work: either merge `env.buffs` into `modDB` for defence-relevant stats (risk:
changes every defence read, needs a spec + the full-suite gate) or teach the defence reads to also
pull `env.buffs`. **Verdict:** E4 is not the cheap win window C1 hoped; it shares the "needs an
engine change" property with E1. Steadfast stays deferred until the buffs→modDB decision is made.

**Net:** both candidate increments are engine changes, not wirings. The adjudication phase is
closed; the engine phase (E1 first, E4's buffs→modDB merge as a decision point) is the next window's
work. Neither should be rushed — E1 is a from-scratch model and E4's merge touches every defence read
(behind the full-suite + score gate).

## Engine E1 first increment (window D1, 2026-12-07) — charge-gain merged-view read + parry-debuff per-hit family

**What the window-C2 design note got wrong:** it scoped E1 as "a from-scratch model", but the
charge-gain increment turned out to be extending a working path. The on-hit/on-kill/on-crit channels
(`<type>ChargeOnHitChance`/`OnKillChance`/`OnCritChance`, `RandomChargeOnKillChance`) already exist and
work for item-sourced mods (ModCache), and the event rates already exist (`approxRates`: kills/hits/
crits). The real gaps were **scope** — gem stats land on `skillModList` while `approxCharges` read
gain only from the player `modDB` — and **yield shape** — a fixed charge count per hit cannot be
expressed as a per-event chance.

**Built (feat commit):**
- `approxCharges`/`sources()` reads the new per-hit yield channel `kind.."ChargesPerHit"` (BASE,
  charges per hit) from the **merged view** — `skill.skillModList`, whose `SumInternal` traces to the
  parent player modDB — so one read counts gem-sourced and player-sourced gain exactly once (window-14
  double-count lesson: never sum both lists). The chance channels stay player-sourced: every stat
  mapped to them today is item-sourced.
- `SkillStatMap.lua`: `consume_parry_debuff_on_hit_to_gain_X_frenzy_charges` → `FrenzyChargesPerHit`
  with `{ type = "Condition", var = "ParryActive" }` — the stat rides the existing "Enemy has Parry
  Debuff" configuration (`Condition:ParryActive` FLAG via ConfigOptions `parryActive`; its
  `ifFlag = "CanParry"` is display-only, `BuildModList` applies the input unconditionally).
- Covers all three gem occurrences: Disengage ×2 (act_dex) and Frenzied Riposte support (sup_dex —
  its `excludeSkillTypes` already prevents double-application with Disengage).
- **Ponytail:** the yield assumes the Parry Debuff is on the enemy for every hit; the configuration
  toggle is the user's declaration of it, with no debuff-uptime share. Upgrade path = a parry-debuff
  uptime model.

**Verification triple (all green):**
- TestCharges new case "gem-sourced per-hit charge gain reads from the skill's merged view" (real
  build: Falling Thunder + Frenzied Riposte + quarterstaff + `parryActive`): on → 3 (capped),
  off → 0, without the support → 0, 90% reduced duration (floored to 1 s) → exact hit rate.
  Full suite **1155/0/0/0** (663.7 s; baseline 1154 + this one).
- `reload_check_driver.py` **FAILURES: 0**.
- Census delta == stats wired (1 unique stat): active **418 → 417**, support **292 → 291**;
  snapshots `act_now.txt`/`sup_now.txt` refreshed to the new state.

**Remaining charge-gain families — the zero-new-rate subset is now exhausted.** Every survivor needs
a rate source that does not exist yet: armour-break (`chance_to_gain_endurance_charge_on_armour_break_%` ×2),
heavy-stun (×2), perfect-timing hit, combo-spend (`chance_%_to_gain_power_charges_per_combo_spent`),
on-stun (`wing_blast_chance_to_gain_power_charge_on_stun_%` ×2), enemy-type-conditioned
(`skill_grant_X_*_charges_against_*` ×6 — needs an enemy-type Condition channel), on-block
(`igneous_shield_gain_endurance_charge_on_block` — needs an incoming-hit-rate model). Dead ends
(re-confirmed by grep this window, no consumer): bolt-load-on-kill, verisium-remnant-on-kill (the
infusion-rate consumer is a different stat), wild-beast-energy-per-hit.

## Engine E1 second increment (window D2, 2026-12-07) — armour-break charge family, no new rate source

**What shipped** (feat, 3 files):
- `CalcPerform.lua` `approxCharges`/`sources()`: new per-hit yield channel `kind.."ChargeOnArmourBreakChance"`
  (percent chance, capped at 100) read from the skill's merged view — the same source as the D1 per-hit
  channel — × `rates.hits`; new breakdown line "from armour break". This refines the D1 claim that armour
  break needed a rate source that does not exist: the hit rate plus a config-declared enemy condition
  covers it, the same shape as the parry gate.
- `SkillStatMap.lua`: `chance_to_gain_endurance_charge_on_armour_break_%` (Armour Break II/III, 15/20%)
  → `EnduranceChargeOnArmourBreakChance` BASE gated by `{ type = "ActorCondition", actor = "enemy",
  var = "ArmourFullyBroken" }` — the established enemy-state pattern (every existing "Fully Broken
  Armour" consumer uses it). The flag is set by the "Is enemy Armour Broken?" configuration, which is
  only offered when `Condition:CanArmourBreak` — the paired support stat
  `armour_break_physical_damage_%_dealt_as_armour_break` grants it, so the gem-pairing guard is
  structural, not assumed.
- `TestCharges_spec.lua`: case "armour break charge chance rides the enemy fully-broken condition"
  (Falling Thunder + Armour Break III + quarterstaff): on → 0.2 × hits × duration (exact, read via
  `EnduranceChargesDuration`), off → 0, without the support → 0, 90% reduced duration (floored to 1 s)
  → 20% of the hit rate.

**Ponytail** (marked in code): every declared hit counts as a full break — no re-break window (the
config tooltip's 12 s Fully Broken state) and no uptime share; the configuration is the user's
declaration, same shape as the parry-debuff gate. Upgrade path = an armour-break uptime model.

**Verification triple (all green):** TestCharges **14/0/0/0**; full suite **1156/0/0/0** (baseline
1155 + this one); `reload_check_driver.py` **FAILURES: 0**; census delta == stats wired (1 unique
stat): support **291 → 290**, active **417** unchanged; `sup_now.txt` refreshed.

**Remaining charge-gain families — recon findings (window D2):**
- Heavy stun ×2 + on-stun WingBlast ×2: poise buildup per hit already exists (`<Ailment>BuildupAvg`
  output vs `monsterPoiseThresholdTable`), but there is no stun *event* resolution — no buildup
  accumulation/decay against the threshold → stuns-per-second. One event model unlocks all four stats.
- Combo-spend ×1 (`chance_%_to_gain_power_charges_per_combo_spent`): combo stacks are static config
  with a requirement gate (CalcActiveSkill; window-14 ponytail: no acquisition/consumption model), so
  "per combo spent" needs the spend-event rate first.
- Perfect-timing hit ×1 (`chance_to_gain_endurance_charge_on_perfect_timing_hit_%`): needs a
  perfect-timing hit rate (timing window model).
- Enemy-type-conditioned ×6 (`skill_grant_X_*_charges_against_*`): needs an enemy-type Condition
  channel (Normal/Magic/Rare/Unique).
- On-block ×1 (`igneous_shield_gain_endurance_charge_on_block`): needs an incoming-hit-rate model.

## Engine E1 third increment (window D3, 2026-12-07) — heavy-stun charge family via the stun-buildup share

**Shipped** (feat `dcc4eb978`):
- `src/Modules/CalcPerform.lua` — new `rates.stuns` in `approxRates`: Heavy Stun events per second
  = `hits * min(HeavyStunBuildupAvg / 100, 1)`, mirroring the freeze share in `doInfusionApprox`
  (a proportional share of hits closes the stun threshold; no accumulation/decay between hits).
  `approxCharges/sources()` reads the new `kind.."ChargeOnHeavyStunChance"` channel from the skill's
  merged view (same source as the per-hit / armour-break channels) × `rates.stuns`; breakdown line
  "from heavy stun".
- `src/Data/SkillStatMap.lua` — `chance_to_gain_endurance_charge_on_heavy_stunning_non_unique_enemy_%`
  (Enduring Impact I/II, 30%) → `EnduranceChargeOnHeavyStunChance` BASE.
- `spec/System/TestCharges_spec.lua` — "heavy stun charge chance reads the stun buildup rate":
  Falling Thunder + Enduring Impact I; on → exact 0.3 × stunShare × hits × `EnduranceChargesDuration`
  (duration read from the output, not hard-coded); no-support → 0; 90%-reduced duration (floors to 1 s)
  → 0.3 × stunShare × hits.

**The second-pass ordering finding (the window's real lesson):** the stun rate must be computed in
`approxRates`, off the *passed* output — not read from the current `env.player.output` inside
`approxCharges`. `doActorCharges` (second pass) runs *before* `calcs.offence`, so the current pass's
`HeavyStunBuildupAvg` is still nil when the charge average is computed; reading the current output
there silently yields 0. `approxRates` receives `env.approxPrev` in the second pass (the first pass's
output), so `rates.stuns` carries the first pass's buildup — the same shape as the `ignites` rate and
the `doInfusionApprox` freeze share. The armour-break channel was immune because it only used
`rates.hits`, which `approxRates` derives from the passed output's Speed/HitChance.

**Ponytail:** the stat's "non-unique enemy" qualifier has no enemy-type Condition channel; the
approximation assumes a normal enemy (the same Power-1 assumption as the freeze rate). Upgrade path =
an enemy-type Condition channel.

**Verification triple green:** TestCharges **15/0**; full suite **1157/0/0/0 in 641.5 s** `DONE exit=0`
(baseline 1156 + 1); `reload_check_driver.py` **FAILURES: 0** (fields 693/700); census delta == stats
wired (1 unique stat): support **290 → 289**, active **417** unchanged; `sup_now.txt` refreshed.

**On-stun Wing Blast — deferred, not dead:** the `rates.stuns` model is the right rate for Wing Blast's
`wing_blast_chance_to_gain_power_charge_on_stun_%` (the skill description confirms "Enemies Primed for
Heavy Stun will be stunned... chance to grant you a Power Charge" — "on stun" *is* heavy stun). But
wiring it is blocked by a constraint the D2 recon did not anticipate: `approxCharges` is
**main-skill-centric** (`env.player.mainSkill.skillModList`). Enduring Impact works because it is a
*support* socketed into the main skill, so its stat lands on the main skill's mod list. Wing Blast's
stat lives on Wing Blast itself — a secondary/utility skill (Talisman shapeshift) that is rarely the
main skill — so the main-skill read never sees it, and the stat is not in the active gem census
(which scans gem metadata, not `act_str.lua` skill data). Wiring it needs either a multi-skill
charge-gain extension to `approxCharges` or a Wing Blast-as-main-skill scenario. The D2 recon's "one
event model unlocks all four stats" holds for the *rate*; the *wiring* additionally needs the
multi-skill model for the on-stun (Wing Blast) pair.

**Remaining charge-gain families (after D3):** on-stun Wing Blast ×2 (deferred — multi-skill model);
combo-spend ×1 (spend-event rate); perfect-timing hit ×1 (timing-window model); enemy-type-conditioned
×6 (enemy-type Condition channel); on-block ×1 (incoming-hit-rate model).

## Engine E1 fourth increment (window D4, 2026-12-07)

**Shipped: the enemy-rarity charge family (Cull the Weak / Killing Palm, x6 stats).**
The `skill_grant_X_{frenzy,power}_charges_against_{normal_and_magic,rare,unique}_monsters`
stats are a fixed YIELD per enemy killed — 1/2/3 charges against normal-and-magic/rare/unique
enemies (fixed: no gem-level scaling; the killing_palm stat descriptions print them as plain
numbers, and the spec confirms level 20) — not a chance. `rates.kills` already existed (config
`approxKillsPerSecond`), so the only new machinery is the yield channel: `kind.."ChargesPerKill"`
in `approxCharges/sources()`, read from the skill's merged view like `ChargesPerHit`, breakdown
"from charges per kill".

**The rarity conditions already existed.** The D3 ponytail predicted "an enemy-type Condition
channel" as the upgrade path; the recon found the engine already declares enemy rarity for the
cull model: `conditionEnemyRareOrUnique` ("Is the enemy Rare?") -> `Condition:RareOrUnique`,
`conditionEnemyMagic` -> `Condition:Magic`, `enemyIsBoss` (list) -> `Condition:Unique` +
`RareOrUnique`; CalcOffence resolves the tiers Unique > Rare > Magic/Normal for cull thresholds
and CalcTriggers uses the same flags for Monster Power. The six stats gate on those existing
flags via `ActorCondition` + `neg` (ModStore ANDs a mod's condition tags and honours per-tag
negation): unique = `Unique`; rare = `RareOrUnique` and not `Unique`; normal-and-magic =
neither — exactly one tier matches any declared enemy, so a boss never double-counts. No new
config option, no new condition, no new rate source.

**Existing case updated, not broken:** "reads skill-sourced charge bonuses once" uses Cull the
Weak as the main skill; its against-* stats were dead before this increment and now contribute
(1 charge per NM kill). Expected values updated (0.05 kills/s, explicit `enemyIsBoss = "None"`)
to include the skill's own yield, keeping every scenario under the maximum of 3.

**Ponytail:** Cull the Weak's text is per *Attack* that kills at least one enemy; approximated
per kill — the two coincide when each killing attack kills one enemy. Upgrade path = a
kills-per-attack distribution. (Killing Palm is genuinely per kill.)

**Wing Blast recon (settles the D3 deferral question):** `wing_blast`/`WingBlast` has ZERO
references in engine code (src/Modules, src/Classes) — the engine does not model secondary
skill *usage* at all, so a multi-skill charge-gain model would have no consumer to feed. The
on-stun Wing Blast pair stays deferred; the multi-skill extension is only worth building once
secondary-skill usage is modeled (or Wing Blast becomes a main-skill scenario).

**Follow-up opportunity:** D3's heavy-stun ponytail ("non-unique enemy" assumed) can now be
tightened with the same machinery: gate `chance_to_gain_endurance_charge_on_heavy_stunning_non_unique_enemy_%`
with `{ ActorCondition enemy "Unique", neg = true }`. Deliberately not done here to keep the
increment single-purpose; one line + a spec scenario when picked up.

**Verification triple green:** TestCharges **16/0** (new case: boss -> 1.5, rare -> 1.0,
magic -> 0.5 exact at 0.5 kills/s with 90%-reduced Power Charge Duration, control skill -> 0;
existing perGain case updated); full suite **1158/0/0/0 in 655.8 s** `DONE exit=0` (baseline
1157 + 1); `reload_check_driver.py` **FAILURES: 0**; census delta == stats wired (6): support
**289** unchanged, active **417 -> 411**; snapshots refreshed (`act_now.txt` <- d4).

**Remaining charge-gain families (after D4):** on-stun Wing Blast x2 (deferred — no secondary
skill usage model); combo-spend x1 (spend-event rate); perfect-timing hit x1 (timing-window
model); on-block x1 (incoming-hit-rate model).

## Engine E1 fifth increment (window D5, 2026-12-07)

**Shipped: the D3 follow-up — heavy-stun "non-unique enemy" gate.** The stat's own qualifier now
gates `chance_to_gain_endurance_charge_on_heavy_stunning_non_unique_enemy_%` (Enduring Impact)
with `{ ActorCondition enemy "Unique", neg = true }` — the same rarity-flag machinery as D4's
exclusive tiers. D3's ponytail ("no enemy-type Condition channel") is closed; this was the last
ungated stat in the charge-gain families.

**Default enemy semantics (proven empirically):** `enemyIsBoss` `defaultIndex = 3` -> `list[3]`
= "Pinnacle" -> the ConfigOptions apply sets `Condition:Unique` (+ `RareOrUnique`) — the engine's
default enemy is a boss-type enemy. Before the gate, D3's case passed because nothing read the
flag; after it, the base scenario zeroed (expected 1.165e-6, got 0) — the gate working as
designed. Fixed by declaring `enemyIsBoss = "None"` in the case (the stat describes a normal
enemy) and adding a declared-Boss scenario asserting 0. Consequence: under default config,
heavy-stun Endurance gain is now 0 — faithful to the stat text (the default enemy is a pinnacle
boss, which is unique); declaring None restores the gain.

**The last three charge-gain families — dead ends, grep evidence:**
- **combo-spend x1** (`chance_%_to_gain_power_charges_per_combo_spent`, Ailith's Lineage Support):
  combo stacks are static config (`Multiplier:ComboStacks` <- ConfigOptions "Combo:" count); the
  only spend-side reader is the damage-multiplier reader (ModParser:1521 "per combo consumed, up
  to N%" -> `Multiplier:ComboStacks` limitVar); combo gain is explicitly not modeled
  (CalcActiveSkill:953-957 ponytail — upgrade path = a full combo acquisition model). No
  spend-event rate -> no channel to hang the stat on.
- **on-block x1** (`igneous_shield_gain_endurance_charge_on_block`, MagmaBarrier): block *chance*
  exists (EffectiveBlockChance, CalcDefence) but no incoming-hit *rate* model exists —
  approxRates keys are speed/hits/accuracy/kills/crits/ignites/stuns only, and a grep for
  hits-taken rates returns nothing. The stat also lives on MagmaBarrier itself and approxCharges
  is main-skill-centric (visible only with Magma Barrier as the main skill).
- **perfect-timing x1** (`chance_to_gain_endurance_charge_on_perfect_timing_hit_%`, Perfect
  Endurance Support; plus perfection-resource stats x2 — Perfection Support, Tasalios Rhythm
  Support): zero engine references to `perfect_timing`/`perfection` in src/Modules + src/Classes.
  The timing window is not modeled at all.

**Census sweep — the charge-gain survey is complete:** no charge-gain stat remains unmapped. The
rest of the census "charge" stats are non-gain mechanics: requirement gates
(`active_skill_requires_X_*`), spend/consume (ChargeRegulation, OilBarrage's electric spit),
Shield Charge / Overcharged Spear / power_charged_zombie internals, and the deferred Wing Blast
on-stun pair (secondary-skill usage not modeled — D4 evidence).

**Verification triple green:** TestCharges **16/0**; full suite **1158/0/0/0 in 684.9 s**
`DONE exit=0` (baseline 1158 + 0 — the boss scenario is an assertion inside the existing case);
`reload_check_driver.py` **FAILURES: 0** (no fixture sockets Enduring Impact); census delta **0**
(no new mappings — condition tightening only): support **289**, active **411** unchanged.

**Charge-gain family ledger — closed:** on-hit/on-kill/on-crit/per-hit (D1 channel + item mods),
armour break (D2), heavy stun (D3 + D5 gate), per-kill rarity (D4). Every remaining unmapped
charge stat is blocked on a model that does not exist (secondary-skill usage, combo acquisition,
incoming hits, timing windows) — each documented above with its upgrade path. The E1 charge-gain
track is DONE; the next engine increment needs a different family (E2 entity, E3 positional) or a
user decision on the blocked models.

## Engine E2 entity-census adjudication (window D6, 2026-12-07)

**Scope:** the D5 close named E2 (entity, ~64 stats across both censuses) as the next family.
This window adjudicates the entity stats family-by-family against the actual engine machinery
(same pattern as the C1/C2 census adjudications) BEFORE committing a build — the E1 precedent was
that scoping first found the cheap shared channel; the question here is whether E2 has one.

**What the engine already models (the full entity inventory, by grep):**
- **Totems** — the only real entity model: ActiveTotemLimit (SkillStatMap:2683-2696, OVERRIDE for
  Splintering Totem's `number_of_totems_allowed_is_1`), TotemLife/TotemDuration/TotemPlacement,
  and the ONE consumer that scales damage-adjacent output: CalcOffence:5393-5397 multiplies
  ailment stacks and hit rate by `activeTotems` for `skillFlags.totem` main skills.
- **Ground** — conditions, not entities: enemy `OnJaggedGround`/`OnChilledGround`/`OnShockedGround`
  and player `OnBurning/Caustic/ConsecratedGround` via ConfigOptions + `Condition` tags;
  ShockBase/ChillBase overrides (CalcPerform:1907 et al.) and ConsecratedGroundEffect
  (CalcPerform:2644). Two REAL DPS consumers exist: `IgniteDpsAsBurningGround` /
  `PoisonDpsAsCausticGround` -> BurningGroundDPS/CausticGroundDPS (CalcOffence:5585-5612).
  Magnitude channel `EnemyJaggedGroundMagnitude` (ModParser:811) exists but has ZERO Calc
  consumers (grep: ModParser only) — mapping to it would be an inert wiring.
- **Stages** — Flameblast/Incinerate minimum-stage channels exist (ModParser:6523-6524
  `Multiplier:FlameblastMinimumStage`), a precedent for stage models, but nothing else.
- **Everything else — zero.** Grep counts in src/Modules + SkillStatMap: `splinter` 0,
  `wildshard` 0, `haemocrystal` 0, `toad` 0, `caltrop` 0; `fissure` only the CreatesFissure
  skillType plumbing (Global.lua:503, ModParser:6513 text->limit mapping) — no count/damage
  consumer; `remnant` only the infusion-remnant model (a different mechanic).

**Per-sub-family verdicts (entity census, act 412 + sup 290 snapshots):**

- **Fissure — ~17 stats** (act: base_number_of_fissures ×2, forge_hammer/fury_of_the_mountain/
  volcanic_fissure max ×4, branching ×2; sup: base_number_of_additional_fissures ×3,
  branching_fissure aoe/damage ×4, number_of_branching_fissures ×2, fissure_on_landing ×1).
  No fissure count or fissure DPS model; fissure damage has no consumer analogous to the
  BurningGroundDPS pair (fissures are zones like ground, but unlike ground-from-ignite nothing
  converts skill damage into fissure output). -> **E2 blocked**; the increment shape is a
  fissure-DPS model for the CreatesFissure main-skill case (Volcanic Fissure etc.), then count
  stats scale it.
- **Ground creation — ~25 stats** (shocking_leap ×3, holy_descent radius, chilling_ice duration,
  aftershocks/jagged-ground creation + durations ×4, doedre toads, stomping_ground, oil-ground
  ignite ×2, briarpatch ×2, ball_lightning interval ×3, solaris expansion, leylines distance,
  gas_arrow per-second aoe ×2, encroaching_ground ×2, ground_effects trigger/cooldown ×3).
  The engine treats ground as a user-DECLARED condition, never simulated: creation params
  (radius, duration ms, expansion rate, interval) have no consumer; no ground-AoE channel
  exists (grep: GroundRadius/GroundArea zero in src/Modules). `jagged_ground_effect_+%` has a
  channel but no consumer -> inert. -> **E2 blocked** behind a ground-entity simulation (radius/
  duration -> enemy coverage share), which is the single biggest build in the backlog.
- **Splintering Totem + Hardy — 11 stats.** All splinter stats are CONSTANT gem stats
  (sup_str.lua:6903-6908: fixed 2/1/-10/-20 values, no player scaling); the one variable stat
  (`number_of_totems_allowed_is_1`) is already mapped. Zero consumers; splinters are not
  totems in the engine's model. -> **E2 blocked, lowest value** (constants only, would need
  totem-action-rate + splinter-count models to move any number).
- **Remnant — ~12 stats** (mana/ward/grim/life remnants: spawn chances, cooldowns, globe storage,
  pickup range ×4, delay ×2, additional chance, allies-instead). None of these remnants are the
  modeled infusion remnants. Spawn-on-event stats additionally need the E1 event bus.
  -> **E2 + E1 blocked**.
- **Orb/globe/bolt/stage internals — ~20 stats** (orb_of_storms ×4, solar_orb ×1, magma_orb ×5,
  coiling_bolts chain ×3 + range ×2, ice_nova frost bolts ×2, shearing bolts ×1, grim pillars ×2,
  ice volcanos/geysers ×2, volcano stages ×8, firestorm bolt frequency ×3, wildshards ×2,
  haemocrystals ×3, ice crystals/fragments ×4, hatching elementals ×4, poison spore ×1,
  trickster shard ×1, burning runes ×1, lineage remnants CDR ×1). Each is a per-gem entity
  parameter (count, stage, range, placement, spawn) with no engine consumer of any kind;
  the volcano stage stats are the closest fit to an existing precedent (Flameblast stages)
  but the stage model is gem-specific. -> **E2 blocked**, no shared channel.

**Conclusion — E2 has no shared channel; unlike E1 it is seven-plus gem-specific builds.**
The E1 charge track worked because one channel (per-hit/per-kill/per-event yield) fed ~6 stats
per increment with real consumers and rate sources already present. The entity census is the
opposite shape: ~64 stats spread over ~8 unrelated mechanics, every one of them behind a
missing simulation (entity count/spawn/expire), and the highest-count sub-families (ground ~25,
fissure ~17) need a full ground/fissure entity model before a single stat moves. There is no
wirable subset today: the only channels that would accept these stats (EnemyJaggedGroundMagnitude)
are inert without a consumer, and wiring inert flags is the exact pattern the reverted-wirings
discipline forbids.

**Decision point for the user (three honest options):**
1. **Pick one end-to-end mechanic** — e.g. fissure DPS for the CreatesFissure main-skill case
   (Volcanic Fissure + Upheaval/Branching supports): a fissure-output model analogous to
   BurningGroundDPS would move ~17 stats. Scope: one new output channel + one config/uptime
   approximation + spec. This is the E2 increment with the best stats-per-build ratio.
2. **Build the ground entity model** (~25 stats, largest single payoff) — a genuine simulation
   (creation radius/duration -> enemy coverage share -> which ground conditions apply). Largest
   build in the backlog; defers everything else.
3. **Close the engine era** — both censuses are adjudicated; accept the documented gaps and move
   to non-census work (build optimizer, UI, performance) until a user build exposes a real gap.

E3 (positional, ~35) and E4 (support->player routing) remain as before: E3's radius counters
share E2's "no entity/position model" blocker; E4 is the buffs->modDB merge decision (touches
every defence read, needs the full-suite gate).

## Engine E2 fissure recon + E3 per-unit pre-adjudication (window D7, 2026-12-07)

**Scope:** D6 recommended the fissure family (best stats-per-build ratio) as the first E2
increment. This window reconnoitred it against the gem data before building — plus a quick
E3 per-unit pass, since E3 was the remaining un-adjudicated direction.

**The fissure mechanics are data-complete except one fact.** All locally verified:
- **Skills:** Volcanic Fissure (act_str:20042, "branching Molten Fissure that deals damage as it
  travels and remains for a duration"), Earthshatter (act_str:4290, "fissure that deals area
  damage to enemies it passes under" + end spike), Forge Hammer (act_str:5836, warcry-shatter
  releases fissures in a spiral), bear Fury of the Mountain, Molten Crash's fissure variant
  (Gems.lua:62 `MoltenCrashFissurePlayer`), Tectonic Slams support ("fissure branching chance").
- **Counts:** `base_number_of_fissures` (Forge Hammer constant 5; gem_stat_descriptions:2831
  "Creates {0} fissures"), Upheaval I/II/III `base_number_of_additional_fissures` 1/2/3
  (sup_str:7712/7752/4846), item stat `skill_additional_fissure_chance_%` (stat_descriptions:
  217200 — also unmapped). Caps: `volcanic_fissure_base_maximum_number_of_fissures` 8 (gem
  constant; "Limit {0} Fissures"), `forge_hammer_base_maximum_number_of_fissures` 10.
- **Branching:** Branching Fissures I/II are ALL constants (sup_str:1094-1150): `number_of_
  branching_fissures` 2, `branching_fissure_damage_+%_final` -40/-30, `branching_fissure_area_of_
  effect_+%_final` -35 ("Branched Fissures deal {0}% more/less damage", gem_stat_descriptions:205).
- **Upheaval's costs are ALREADY wired:** its statMap maps `support_additional_fissures_damage_+%_
  final` -> Damage MORE (Hit) and `support_additional_fissures_skill_speed_+%_final` -> Speed MORE
  (sup_str:7701-7708); only the count stat is unmapped. Same for the `fissure_skills_limit_+`
  item stat — ModParser:6510-6520 already maps "(%a+) skills have +N to limit" with
  fissure -> `CreatesFissure` -> AdditionalCooldownUses.
- **Duration:** `base_skill_effect_duration` 12000ms -> `skillData.duration` (SkillStatMap:11,
  /1000). Duration consumers in the engine: totem duration (CalcOffence:2186) and ailment
  duration scaling (CalcOffence:5367) — nothing zone-damage.
- **Fissures have their own damage scaling stat id:** `spike_slam_fissure_damage_+%_final`
  ("Fissures deal {0}% more Damage", skill_stat_descriptions:32584) — referenced only in
  descriptions; no gem statSet and no engine consumer carries it.

**The missing fact — fissure damage semantics.** The data gives count, branching, caps, and
duration, but NOT the fissure's damage:
1. Travel damage: Earthshatter's text ("fissure that deals area damage to enemies it passes
   under") implies the fissure is the DELIVERY of the skill's area hit — the engine already
   models that as the area attack hit; nothing to change.
2. Lingering damage: "remains for a duration" (12 s) is a second damage source with no base
   value in any stat, no engine consumer, and no local ground truth (PI_OFFLINE; the wiki is
   not in the repo). `spike_slam_fissure_damage_+%_final` proves fissures scale damage
   separately, but not the base.
3. Count scaling: whether N fissures = N additive damage instances (additive DPS) or coverage
   (same damage, more enemies hit) is undeterminable from the data.

**Verdict:** building the fissure model now would be guessing the one quantity that matters —
the discipline forbids it. The wiring shape is ready (count/branch/duration channels, the
CreatesFissure skillType gate, Upheaval costs already applied); ONE user fact unblocks it:
*what does a fissure actually deal in PoE2 — base damage relative to the slam, hit/tick/DoT
shape, and how does fissure count scale total output?* With that, the increment is a
lingering-fissure output channel analogous to BurningGroundDPS (CalcOffence:5585-5612) +
count/branch scaling + spec (~17 stats move).

**E3 per-unit pre-adjudication (the remaining un-adjudicated direction):** the `PerStat`
condition channel is real and working (ModStore:605-640; precedents: per-5-rage attack Speed /
crit SkillStatMap:742/881, PerStat Armour/Evasion :1109/1112, PerStat Int :102, PerStat
ChainRemaining :2114) and reads any actor-tracked stat with div/limit. But the census per-unit
stats need models that don't exist: Arctic Armour stacks (engine has only Vaal Arctic Armour
mitigation, CalcDefence:2214 — no stack counter), Measured Speed stacks (none), Entangle
applied stacks (none), and the per-ward-spent family x4 (spend events — E1). Rage IS tracked
(`Multiplier:RageStack` <- config, ConfigOptions:1071) but every census rage stat is a
gain/lose/skip event (E1), not a scaling stat. -> **E3 per-unit: blocked, no quick win**;
the rest of E3 (~35) is radius/position + recent-history — the same "no model" verdict the
support census gave it. No cheaper direction exists outside the E2 builds.

**State of the decision point (unchanged, now sharper):** (a) user provides the fissure damage
ground truth -> fissure increment (~17 stats, wiring shape ready); (b) ground entity model
(~25 stats, biggest build); (c) close the engine era — both censuses adjudicated, E1/E2/E3
backlog fully mapped with upgrade paths.

## E4 Steadfast routing + C2 correction (window D8, 2026-12-07)

**Scope:** with E1/E2/E3 blocked on models that don't exist, E4 ("small") was taken next: route
Steadfast's player-defence stats. This window **corrects window C2's E4 verdict** and ships the
first E4 wiring.

**C2 was wrong about the endpoint.** C2 ("E4 is deeper than window C1 estimated") traced the buff
path only as far as `env.buffs` (CalcPerform:2743-2760) and grepped CalcDefence for `env.buffs`
reads — zero matches — concluding player-defence stats "do not reach their consumer through the
existing buff path" and that E4 needed an engine change (merge `env.buffs` into `modDB`). The
merge **already exists**, two blocks later in the same file: CalcPerform:3775-3783,
`for _, modList in pairs(buffs) do modDB:AddList(modList) end` — every applied buff is merged into
the player modDB before defence runs. C2's grep missed it because the merge lives in CalcPerform,
not CalcDefence. No engine change was needed; the real gap was upstream: Steadfast's stats have
**no statMap entry at all** (neither in the gem's statSet nor in SkillStatMap), so they never
become mods.

**The verified chain (all local, all grep/sed-checked before building):**
1. `constantStats` DO flow through the statMap pipeline: `buildSkillInstanceStats` appends them
   (CalcTools:243-247) and `mergeStatSet` looks every stat up via `set.statMap[stat]`, whose
   metatable falls back to the global SkillStatMap (Data.lua:949-960).
2. A `{ type = "GlobalEffect", effectType = "Buff" }` tag separates the mod from `skillModList`
   into `activeSkill.buffList` (CalcActiveSkill:1152-1226); non-matching mods are inserted with
   their tags intact (:1220).
3. The apply pass scales by the player's BuffEffect (`modStore = modDB` when the mod's source is
   the support gem, not the main skill — :2789-2797) and `mergeBuff`s into `env.buffs`.
4. `env.buffs` merges into the player modDB (CalcPerform:3777).
5. Consumers read the player modDB: `StunThreshold` = `modDB:More("INC", nil, "StunThreshold")`
   (CalcDefence:2858); `Condition:Channelling` is auto-set when the main skill is a channel skill
   (CalcPerform:394-396, `doActorAttribsConditions` writes `modDB.conditions` directly) and is the
   same tag ModParser:1865 gives item mods "while channelling".

**Shipped:** `support_steadfast_stun_threshold_+%_final_while_channelling` -> `StunThreshold`
MORE 50 (gem text: "You have {0}% more Stun Threshold while Channelling" — MORE per the
`+%_final` convention), GlobalEffect Buff (effectName "Steadfast", per the Rage precedent at
SkillStatMap:3216) + `Condition:Channelling` gate (SkillStatMap, after `stun_threshold_+%`).
Spec `spec/System/TestSteadfastSupport_spec.lua` (4/4): x1.5 StunThreshold with Steadfast I on a
channel main (Flameblast); Steadfast II keeps the stun half; structural check (condition set +
gated MORE mod on modDB, source `Skill:SupportSteadfastPlayer`); negative case — channel skill in
the group but a non-channel main -> StunThreshold unchanged (the gate holds regardless of whether
the off-main skill's buff is processed). Full suite gate: 1162/1162.

**Deliberate deferral — the AilmentThreshold half.** Steadfast II's
`support_steadfast_ailment_threshold_+%_final_while_channelling` is left unmapped: its only
consumer is `output.AilmentThreshold = calcLib.val(modDB, "AilmentThreshold")` (CalcDefence:2087),
and `calcLib.val` returns 0 when `Sum("BASE") == 0` (CalcTools:51-58) — no BASE source exists
anywhere (`PlayerAilmentThresholdLifeFactor` in Misc.lua:103 has zero consumers), and the TODO at
CalcDefence:2086 already flags the calcLib.val refactor. Wiring it now would be inert (the
comment in the SkillStatMap entry records this). The StunThreshold consumer has no such guard —
`More()` is an independent multiplier — so that half is live today.

**E4 status:** the routing question is settled (buffs DO reach modDB; the pattern is
GlobalEffect + condition tags, no new engine machinery). Remaining E4 = mapping any other
player-defence support stats the census finds, same shape as Steadfast's stun half, each behind
the same spec pattern. The "buffs→modDB merge decision point" C2 deferred is dissolved — the
merge was always there.

**E4 completion adjudication (2026-12-08, window E).** Census sweep for remaining
player-defence support stats (the E4 "same shape as Steadfast's stun half" criterion) found
**no clean E4 wire left**. Every candidate belongs to a different mechanic:

- `rip_support_life_regeneration_rate_+%` (sup_str, Rip gem) — **verified**: it sits in the Rip
  gem's `constantStats` beside `create_life_remnant_on_melee_kill_bleeding_enemy_%` and
  `rip_support_life_remnant_creation_radius`; it is the Life-Remnant spawn/buff loop (A8/E2),
  not an unconditional player buff.
- `support_greatwood_life_regeneration_rate_per_minute_%_per_totem_in_radius` — **E3 positional**
  (totem-in-radius count), per the Cirel's-totem precedent (L2065).
- `support_life_flask_charges_gained_+%_final_from_killing_blow` — needs the flask-charge
  killing-blow trigger, not a player-buff wire.
- `support_healing_runes_healing_per_ward_spent_` / `..._maximum_ward_spent_per_pulse_` — ward-spent
  healing machinery, not a player-buff wire.
- `support_minion_pact_user_life_%_removed_from_nearby_minion` — a minion *cost* (player pays Life
  for the minion), not player defence.

The Steadfast **AilmentThreshold** half stays deliberately deferred: `calcLib.val` returns 0 when
`Sum("BASE")==0` and no BASE source exists (`PlayerAilmentThresholdLifeFactor`, Misc.lua:104, has
zero consumers), so wiring `support_steadfast_ailment_threshold_+%_final_while_channelling` now would
be inert; fixing it needs the CalcDefence:2103 `calcLib.val` refactor + a game-mechanics decision on
the player ailment-threshold formula (an engine window, not a stat wire).

**Verdict: E4 is complete** — routing settled (buffs reach modDB via GlobalEffect + condition tags),
Steadfast stun half shipped (D8, spec 4/4), AilmentThreshold half documented as a deliberate inert
deferral, and the census confirms no pure player-defence support stats remain unmapped.

---

## Window D9 — cost carriers: the "engine mini-task" was already built (committed)

**Verdict correction.** The recovery/cost bullet (~1978) scoped `sacrifice_%_life_on_skill_use` /
`lose_%_of_life_es_and_mana_when_skill_is_used` as an "engine mini-task (cost carrier)". Recon
showed the channel already exists and is exercised by items: `<Resource>CostBase` +
`PercentStat(stat, percent=1)` is the engine's percent-valued-stat convention
(`recover_%_maximum_life_on_cull`, SkillStatMap:722; item mods "cost an additional x% of maximum
Life/ES/Mana" use the same CostBase shape, ModParser:3340/6484/6487), and
`base_skill_ward_cost_as_%_of_life_and_mana_cost` (SkillStatMap:2020) is the precedent for one
stat feeding several pool-cost mods. No new machinery was needed — D8's lesson (grep the consumer
before scoping a mini-task) applies again.

**Chain verified end to end.** constantStats → statMap → `mergeStatSet` into the supported skill's
`skillModList` (CalcActiveSkill:801-803, support gems merged at :803); `skillModList`'s parent is
the player modDB (CalcActiveSkill:546) and `actor` is inherited (ModStore:67), so `PercentStat`
reads the player's computed pools via `GetStat`'s `actor.output` path (ModStore:428). CalcOffence
costs: fixed `costs.order` list (Mana/Life/ES are `upfront=true`, CalcOffence:2253-2255) →
`CostBase` summed at :2296 → `output.<Resource>Cost` at :2368. The `LifePercent`/`ManaPercent`/
`WardPercent` rows in `costs.order` are vestigial — nothing feeds their CostBase — which is why
the item precedent's CostBase+PercentStat shape is the live channel.

**The floor trap.** `PercentStat` with `floor=true` floors `pool × percent/100` *before* scaling
by the mod value (ModStore:654-700): at `percent=1` that is `floor(pool/100)` = **0 for every pool
under 100** — a fresh build would pay nothing. The `LifeOnKill` precedent (percent=1, no floor) is
the correct shape; rounding stays with the engine (`ceil` at mod eval, `floor` at finalBaseCost).

**Wired (SkillStatMap, after the ward-cost entry):**
- `sacrifice_%_life_on_skill_use` → `LifeCostBase` + PercentStat(Life). Gems: Extraction 10,
  Sacrificial Offering 15, Guatelitzi's Ablation 25 (the spec caught the initially misremembered
  values — gem `constantStats` at sup_int.lua:4694/7834/5379 are ground truth, not memory).
- `lose_%_of_life_es_and_mana_when_skill_is_used` → three mods (Life/ES/Mana CostBase), Atziri's
  Impatience (value 25, sup_dex.lua:454). Description id 618: "Lose {0}% of maximum Life, Mana,
  and Energy Shield when you use Supported Skills".
- **Deferred:** `lose_x%_of_life_per_5_rage_on_supported_skill_use` (Medved's Felling, other.lua)
  — the per-5-Rage factor has no stat channel (rage is a `Multiplier:RageStack`, PercentStat reads
  stats); recorded in the SkillStatMap comment.

**Harness note (spec authoring).** Two `PasteSocketGroup`+`OnFrame` cycles on one build leave the
offence outputs stale (the second frame's `LifeCost` is the previous frame's) even though the main
skill and socket group update correctly — player stats (Steadfast's StunThreshold) recompute fine,
per-skill offence outputs do not. `TestCostCarrier_spec.lua` therefore uses one calc per build and
an explicit `newBuild()` between compared builds. Worth remembering for any future offence-output
before/after spec.

**Spec** `spec/System/TestCostCarrier_spec.lua` (4/4): Atziri's on Blink (cooldown spell) =
`ceil(25 × pool/100)` per resource with the mana portion proven by ManaCost; bare Blink stays
cost-free; Extraction on Spark = `ceil(10 × Life/100)` with mana cost untouched (sacrifice is
life-only); `+100 to maximum Life` scales the life cost with the pool. Full suite gate:
1166/1166 (876 s), +4 from this spec.

**Status.** The cost-carrier row in the engine-family backlog is struck through. With D8 (E4
routing) and D9 (cost carriers) done, the support census has no wireable stats left outside the
E1–E4 engine families; the "nothing further can be wired until E1–E4 land" conclusion (~2030)
stands, now with two demonstrated counter-examples of *scope* corrections (not wiring) in D8/D9.

## Window D10 — census refresh, cheap-win sweep, E1 recalculation: the gem-census engine era is closed (committed)

**Census re-run (fresh ground truth).** The snapshots (`sup_now.txt` 289, `act_now.txt` 411) were
from 2026-12-06; D8/D9 changed the mapping since. Re-ran both. The in-sandbox invocation needed a
fix — `run.py`/`run_active.py` bootstrap a Windows DLL (`runtime/lua51.dll`) through
`OptimizeBuild.run`, which does not load on Linux. The census scripts run directly with luajit
from `src/` plus the runtime lua path (this is the canonical sandbox invocation):

    cd src && luajit -e "package.path='../runtime/lua/?.lua;../runtime/lua/?/init.lua;'..package.path" \
        <census_script>            # gem_census/unmapped_stats.lua | unmapped_active.lua

(A `run_sandbox.py` wrapper was left in the gem_census folder, but the DLL bootstrap it inherited
does not work in-sandbox; use the luajit line above.)

- **support: 286 unique unmapped** (was 289). Diff vs `sup_now.txt` = exactly the three D8/D9
  wirings (`support_steadfast_stun_threshold_+%_final_while_channelling`,
  `sacrifice_%_life_on_skill_use`, `lose_%_of_life_es_and_mana_when_skill_is_used`) — both windows
  verified against fresh data, no collateral drift.
- **active: 411 unique unmapped — unchanged**, list identical to `act_now.txt` (D8/D9 wired only
  support stats, as expected).

**Cheap-win sweep — the D8/D9 pattern applied once more, found nothing.** Every remaining candidate
was checked against existing channels before scoping any build:

- `active_skill_stun_threshold_+%_while_performing_action` (Runic Reprieve) and
  `runic_fortress_stun_threshold_+%_final` (Refutation) target the same `StunThreshold` MORE
  channel D8 wired — but the required conditions do not exist: zero hits for
  `Condition:PerformingAction` / `Condition:RunicFortress` anywhere (only `Condition:Channelling`,
  ConfigOptions.lua:1277/1281). "Performing action" semantics are not adjudicable offline (which
  engine states count as an action?). Blocked.
- `recover_%_maximum_mana_on_cull` (ManaOnCullSupport): the `LifeOnKill` precedent is real and
  live (consumer CalcOffence.lua:4672-4676, display CalcSections.lua:1259) but life-specific; a
  mana variant needs a new stat + consumer + display + spec for ONE gem stat. Fails the ladder at
  rung 1 — not worth building at that scope.
- `support_charged_shots_recover_%_mana_cost_on_use` (value 100): cost-refund semantics ("recover
  X% of their Mana cost when used"); no refund channel exists. Skip.
- Guard / Recoup / Maim / Daze channels: Guard exists (CalcDefence.lua:3152 `modDB:Max(nil,
  "Guard")`) but the census guard stats are on-stun event-gated; Recoup, Maim and Daze have no
  SkillStatMap channel at all.
- Act-census defence/cost/recovery sweep over fresh `act_d10.txt`: ward-spent conversions
  (Animus Exchange, Hollow Shell), bell thresholds, toxic-domain cost quirks, bone-offering hit
  threshold — all event/entity-gated or missing-channel. Nothing wireable.

**E1 recalculation — the bus no longer pays for itself.** C2's "~120+ stats" predates D1–D5
(charge-gain slice closed, ledger closed in D5) and D6–D9. Fresh count over `sup_d10.txt` +
`act_d10.txt`:

- ~55 support + ~19 active stats match event keywords (`on_hit/kill/stun/crit/use/block/consume/
  recently/trigger_`).
- Of the examined subset, the large majority are **entity-gated** (haemocrystals, wildshards,
  verisium remmant, flame pillars, splinter explosions, corpse consumption, ice crystals, bolts,
  hex transfer, ballistics/shrapnel) → E2, blocked on missing entity data (zero dat hits for
  splinter/wildshard/haemocrystal/toad/caltrop, per D6/D7), or **enemy-state gated** (vs
  full-life/bleeding/frozen/pinned enemies, shock-of-X-enemies, within-X-units) → E3.
- **~15–25 pure-stat candidates remain** (maim_on_hit, instability_on_crit,
  recoup_on_minion_death, refresh_ignite_on_crit, consume_maim_to_break_armour,
  consume_power_charge_for_curse_duration, load_a_bolt_on_kill, rage_skip_consume, guard_on_stun,
  culling_strike_threshold_on_cull, ...). Checked each for an effect channel: the maim/daze/
  instability/recoup/bolt/curse-duration/armour-break-magnitude channels mostly **do not exist** —
  the bus alone unblocks almost none of them; each stat would need an event model AND a
  per-mechanic effect channel.

**Verdict:** the E1 bus fails the ladder at rung 1 (YAGNI) at the remaining scope — a from-scratch
build (D1–D5 precedent: five windows for ~10 charge-gain stats, several dead ends) for ~15–25
stats that mostly need a second mechanic each. **The gem-census engine era is closed at the
current scope.** What remains, by track:

| Track | Stats | Status | What unblocks it |
|---|---|---|---|
| Fissure (E3 subset) | ~17 | data-complete, damage semantics unknown | user answer to the three D7 questions |
| E2 entity model | ~64 | no local entity data | dat/source access for splinter, wildshard, haemocrystal, toad, caltrop, ... |
| E3 positional/recent-history | ~35 | no model | per-stat design (radius counters, recent history) |
| E1 event bus | ~15–25 | recalculated, low ROI | user approval to build despite the recalculation |

**Open decisions for the user:** (a) answer the fissure questions / point at a source → the fissure
output channel (~17 stats) becomes the next build; (b) pivot to optimizer/UI/perf work (the
engine era behind us; docs/buildOptimizer.md track); (c) approve the E1 bus anyway; (d) something
else. Recommended: (a) or (b) — (c) does not clear the YAGNI rung at the remaining scope, and
wiring anything else would mean guessing semantics, which the discipline forbids.

## Window D11 — non-gem gap census (Type 1 vs Type 3) and the first parser-fix increment (in progress)

The gem-census engine era closed at D10. Per the plan's non-gem track, D11 re-ran the **whole-data
unreadable-line census** (`src/CalcGaps.lua`) and started triaging by mechanic, defence-first.

**Fresh census (ground truth).** `gem_census/gaps_d11.tsv` → **841 unreadable lines** (the plan's
Nov-2026 table had 892; ~51 lines closed in the passes since). Mechanic-group breakdown:
Other 361, On-kill/hit/triggers 133, Recovery/leech/regen 93, Ailments 57, Charges 55,
Spirit/reservation 32, **Stun/block/parry/Guard 27**, Minions 24, Curses 20, Movement 18,
Ground 11, Flasks/charms 5, Infusion/Archon 4, Thorns 1.

**Triage lens.** Each line is classified **Type 1** (parser gap — a real channel exists, the line
just doesn't read) vs **Type 3** (missing mechanic — no consumer/channel in the engine). Only
Type 1 with a live channel gets wired this window; Type 3 is recorded and deferred (no inert
wirings, no guessing semantics — the standing discipline).

**Increment 1 — "Empowered Attacks have 50% increased Stun Buildup" notable (Type 1, CLOSED).**
- Gap: `gaps_d11.tsv:381`, source `notable`, group *Stun/block/parry/Guard*. Parsed to **NIL**;
  also cached as a failure at `ModCache.lua:7181`, so the stale literal short-circuited any fix.
- Channel + gate already existed: `EnemyHeavyStunBuildup` (`SkillStatMap.lua:1891-1897`, parsed via
  the "stun buildup" subject at `ModParser.lua:904`); `Condition:Empowered` is live
  (`CalcSetup.lua:1081`, `CalcActiveSkill.lua:431-439`, `CalcPerform.lua:2839-2842`); the gate
  convention is `["with empowered attacks"]` (`ModParser.lua:1098`) / `["during empowered attacks"]`
  (:1903).
- **Fix:** new `preFlagList` subject entry at `ModParser.lua:1337-1338` —
  `["^empowered attacks have "] = { flags = ModFlag.Attack, tag = { type = "Condition", var = "Empowered" } }`
  — placed after `^melee attacks have` (the subject-prefix home, not `specialModList`, so the general
  form wins the scan). Verified on a fresh parse: `EnemyHeavyStunBuildup INC 50`, `flags=1`
  (ModFlag.Attack), single `{type=Condition, var=Empowered}` tag.
- Spec: `TestParserOther_spec.lua` — `it("reads Empowered Attacks stun buildup behind the empowered
  gate", …)` using the file's `parse()` helper (clears `modLib.parseModCache[line]`), asserting
  name/type/value/flags + the Empowered condition var.
- Stale literal `ModCache.lua:7181` deleted (the `0caa77e9b` template: parser fix + spec + delete the
  stale literal so the census/GUI — which load the cache — reflect the fix). The concatenated variant
  at :7182 is kept (still leaves an `extra` residue — a separate gap, not in this census).
- **Verification:** spec 13/0; **full suite 1167/0/0 (837.9 s)** (`full_suite_d11.log`). The
  in-sandbox `REGENERATE_MOD_CACHE` run errors at item-DB load before `SaveModCache` (headless
  promptMsg), so cache sync is asserted by CI, not locally; the line exists only in ModCache.lua
  (not in any `src/Data/*.lua` item-mod file), so CI's itemMods-only regen never re-parses it.

**Adjudicated & deferred this window (Type 3 / blocked — no inert wiring):**
- **Flask/charm "Recover X Life/Mana when Used" (17 lines: 16 affix + 1 unique).** `FlaskAdditionalLifeRecovery`
  is real but is a recovery-*on-event* multiplier, not a flat "recover X on use"; the charm pipeline
  (`Item.lua:2645-2700`) has no recovery fields; source affixes `CharmGainManaOnUse1-4`
  (`ModCharm.lua:42-45`) carry `statOrder={927}` → wrong description. Rabbit hole — deferred.
- **"Your Heavy Stun buildup empties 50% faster."** `HeavyStunBuildupAvg` is *offensive* buildup you
  inflict (`CalcOffence.lua:5765` poise loop); the player-side gauge with decay is not modelled. Type 3.
- **D11 recovery cluster (93 lines).** No flat-recovery channel for affix text — Type 3, deferred.

**Increment 2 — adjudication of the named next clusters (all Type 3 / deferred; no inert wiring).**
Each was channel-checked by grep before any build:
- **Stun/block/parry/Guard remainder (26 lines):** almost all on-event ("…when you Heavy Stun…",
  "…on Block…", "…when you are Stunned…") → E1 event-bus territory (YAGNI-failed at D10), or a
  missing mechanic. `15% increased Magnitude of Daze` / `25% increased Daze Duration`: **no
  DazeMagnitude/DazeDuration channel exists** — Daze is only `DazeChance` + the `Dazed` actor
  condition and is absent from the poise/magnitude ailment loop (`CalcOffence.lua:5748` covers
  Freeze/Electrocute/HeavyStun/Pin). Type 3.
- **`Life Leech can Overflow Maximum Life` + flask-overflow uniques (5 lines): WIRED (window 10, A10).**
  "can Overflow" is a cap-removal toggle; the only overflow channel (`Overflow<resource>Recovery`,
  `CalcDefence.lua:1789`) is a flat additive *recovery magnitude*, and leech capping is a separate
  system — so there is no first-principles static observable (the engine models pools as static, with
  no over-cap buffer). Built per the D12 analogy (recovery-term / flask-share pattern) as a structural
  guess: the 5 lines parse to flags (`LifeLeechOverflow`, `LifeFlaskOverflow`, `ManaFlaskOverflow`,
  `RunicWardOverflow`, `ManaRegenOverflow`; `ModParser.lua` specialModList after GhostReaver), and
  `optimizer.Survivability` adds an `approxOverflowRecovery` config share of the pool to the
  recovery-equivalent term `x` (headroom/pool = share), gated on a life/ward flag so a build without
  overflow never scores headroom; mana overflow is parsed for census but not scored (mana is not a
  survivability pool). Ponytail: whole-pool share, not per-resource; the 150% in-game ceiling precedent
  (Silks of Veneration / Mutable Star) caps the useful share near 50. Upgrade path = per-resource
  headroom + measured over-cap behaviour (Phase 6). Spec: `TestParserOther_spec.lua` overflow family;
  reload-check FAILURES 0 (gated off by default, share 0).
- **`(51-100)% more Recovery if used while on Low Mana` ×5 + `10% chance to Recover 10% of maximum
  Mana when you use a Skill` (6 lines):** the `LowMana` condition is live (`ModParser.lua:1848-1850`)
  but these ride the flask-recovery pipeline already adjudicated a rabbit hole this window, and the
  on-skill-use one is on-event recovery. Type 3 / deferred.
- **Blocked-hit damage / knockback-on-block lines:** on-event + no blocked-hit-damage channel. Type 3.

Impale stays untouched (legacy PoE1, `output.ImpaleChance`/`ImpaleChanceOnCrit` hard-zeroed at
`CalcOffence.lua:~5107`). **Verdict so far:** the one clear Type 1 win in the defence-first sweep was
the empowered-stun notable (increment 1); the remaining named clusters fail the ladder at the
missing-mechanic rung — mirroring the gem-census era closing at D10. An exhaustive Type 1 sweep of
all 841 lines is the only way to find more of increment 1's kind; the named/visible clusters are done.

---

## 2026-12-07 — Window D12: external ground-truth recon for the entity track (research only, no code)

**Directive**: the E2 fissure increment was blocked on damage semantics (D7 questions). The user
directed a deeper research pass with source discipline: **PoE 2 only — poedb-class databases and
official-style sources, never PoE 1 data masquerading as PoE 2** — and the same check applied to
every other open question of this kind, all documented here.

### Source discipline — the PoE 1 trap (recorded so nobody falls into it later)

- `poedb.tw/us/Volcanic_Fissure` returns **PoE 1** text ("winding fissure", "Projectile Speed: 6
  metres per Second", damage 178–345%) — poedb.tw/us is the PoE 1 database; the PoE 2 data lives
  under different hosts. **Use**: `poe2db.tw`, `poe2wiki.net`, `poe2dat.com`, `poe2database.com`,
  `exileindex.com`, `vaal.tools`, `pathofmuffins.com`, mobalytics poe-2.
- `pathofexile.fandom.com/wiki/Earthshatter` ("Fissure damage only hits enemies 1 time per attack,
  no matter how many fissures it creates") is the **PoE 1** wiki — that PoE 1 rule must NOT be
  applied to PoE 2 (PoE 2 fissures aftershock repeatedly, capped per fissure at 0.2 s).
- **Reddit is hard-blocked from this environment** (reddit-access skill: HTTP 403 ×3, Cloudflare
  wall, no Wayback snapshot; skill degrades honestly per its own rules). Reddit facts below are
  cited from search-index snippets with author + date, never invented; load-bearing claims would
  need the user to paste the thread text.

### Fissure damage semantics — RESOLVED as far as public data goes (was: D7 question 3)

1. **The fissure's damage is the creating skill's own attack damage** — no separate fissure base.
   Volcanic Fissure has exactly one damage line: 63% at gem 1 → 166% at gem 20 → 319% at
   gear-extended 40 (exileindex.com, values sourced from poe2db.tw). Community confirmation:
   "it basically takes your Attack Damage and multiplies that by [the fissure's %]… if you scale
   your attack damage, you'll scale your fissure damage. Furthermore as 100% of physical dmg gets
   converted to fire damage, you can also scale it with fire damage" (u/REVATOR,
   r/pathofexile2builds, 2025-09-20 — the fissure in that thread is a Leap-Slam/Crater-family
   fissure with its own "Attack Damage: 211%" tooltip line).
2. **Travel damage = delivery of the skill's area hit** — Earthshatter text: "Deals damage along
   the fissure's path and in a 1 metre radius around the emerging spike" (poe2database.com). This
   CONFIRMS D7 inference #1: the fissure-travel part of the hit is already modelled as the area
   attack; no new source needed for it.
3. **Aftershock = the fissure's damage dealt AGAIN** to enemies standing on it; triggered by ANY
   Slam (not only the creating skill — Volcanic Fissure: "Using a different Slam on a Molten
   Fissure creates a spreading Aftershock"); it propagates to the entire connected web of fissures
   no matter where the slam lands; **hard per-fissure cooldown 0.2 s, NOT modifiable by any
   method** (poe2wiki.net/wiki/Fissure; vaal.tools; u/throwaway857482 "The guide to molten
   fissures no one asked for", r/PathOfExile2, 2026-05-13, 98 points — search-index snippet).
4. **Per-gem aftershock constants exist as their own damage lines**: Earthquake's Aftershock
   carries "Attack Damage: (184–666)%" + "Aftershock radius is (0.6–1.2) metres" (poe2wiki.net
   /wiki/Aftershock). So the general rule "Aftershock deals the same damage as the initial impact,
   in the same area" is overridden per-gem — the fissure/aftershock damage base is PER-SKILL and
   must be read from that skill's data, not assumed.
5. **Still open** (cannot be settled from public pages; recorded honestly):
   - exact fissure-count → output mapping: additive aftershock instances vs. enemy-coverage
     (the Reddit guide text cuts off right before the count discussion; Reddit unreachable here);
   - coverage/uptime approximation is still a design choice — house precedent
     (`approxESRechargeUptime`, `approxFlaskUptime`) applies: ponytail-marked approximation with
     the ceiling named.

**Build consequence**: the E2 fissure increment can be built with sourced semantics — fissure
output = creating-skill damage × per-gem aftershock constant × f(fissure count, slam rate, 0.2 s
per-fissure cooldown, 12 s duration, web coverage). The only unsourced piece is the count-mapping
shape, which is a design decision with precedent, not a missing fact.

### Ground mechanics (~25-stat track) — facts established

- **Jagged Ground**: slows enemy movement speed 20% in area (vaal.tools/mechanics/jagged_ground).
  Earthquake precedent (poe2wiki /wiki/Melee): duration 4 s, radius 1.8 m, Limit (2–4) patches,
  "Cannot create Jagged Ground on top of an existing patch, or if you already have the maximum
  number of active patches", and the ground **erupts in an Aftershock after the duration** — the
  damage source is the eruption (aftershock damage line), the ground itself is a debuff surface.
- **Ground Surfaces** (mobalytics.gg/poe-2/guides/ground-surfaces — 403 on direct fetch, search
  snippet): a ground surface applies Buffs to creator/allies or Debuffs to enemies, per-type
  default effect + base duration table. Ground = condition delivery + (sometimes) eruption damage.
- Build shape unchanged from D6: radius/duration → enemy-coverage share simulation; the eruption
  damage rides the same aftershock channel as fissures. The engine's existing ground-condition
  channels (`OnJaggedGround` etc. — D11 finding: `EnemyJaggedGroundMagnitude` has ZERO Calc
  consumers) remain inert until a coverage model lands.

**A2 adjudication (2026-12-08, task #7 investigation) — NOT quick stat-wiring; needs a focused engine window.**
Findings that rule out a fissure-style (A1) share+term build:
1. **Magnitude channels are inert** — `EnemyJaggedGroundMagnitude` / `JaggedGroundMagnitude`
   (Misc.lua:90, ModParser:814) have ZERO consumers anywhere in `src/Modules`/`src/Classes`
   (re-confirmed by grep; `EnemyJaggedGroundMagnitude` appears exactly once in ModCache, parsed
   never read). Wiring the gem stats to them would be prohibited inert wiring.
2. **No enemy-movement-speed channel exists** — the 1.0 Jagged Ground slow (−40%, official notes
   L581) has nowhere to surface; pob2 does not simulate enemy movement, so the slow is out of the
   output model entirely.
3. **The `approxFlaskUptime` analogue is a poor fit** — `FlaskUptimeShare` / `ESRechargeUptimeShare`
   are consumed in **BuildOptimizer survivability** (BuildOptimizer.lua:243/264), not the calc
   modules. Jagged Ground is a DPS/debuff mechanic, not a survivability/recovery term, so the
   D12-table analogue (patch-coverage share) does not map onto a clean consumer.
4. **The functional Jagged Ground DPS effect is already modelled** — the `OnJaggedGround` enemy
   condition is set by manual config (`conditionEnemyOnJaggedGround`, ConfigOptions:2073) and
   consumed by wired item/passive mods (ModParser:2616 aggravated-bleed chance, :2618 enemies-in-
   Jagged-Ground take increased Damage). The census's ~6 jagged gem stats (duration / effect /
   creation-conditions) have no output consumer without a ground-coverage simulation.

**What a focused window must build (D6 shape):** (a) verify whether the Earthquake/Jagged-Ground
eruption already rides the aftershock accumulator (`AftershockChance`, SkillStatMap:3044; if it
does, eruption damage is already covered); (b) design the coverage-share consumption — either a
new enemy-coverage channel that scales the binary `OnJaggedGround` consumers, or a calc-time
share-scaled damage-taken term; (c) decide whether the gem duration/effect/creation stats map to
real channels or are documented dead-ends. Until then the manual `OnJaggedGround` condition
remains the Jagged Ground model, and no inert wiring is landed.

**A2 focused window (window 11, 2026-12-08) — all three questions answered; CLOSED as
documented dead-ends, no wiring landed.**
- **(a) Aftershock accumulator verified — ground creation does not ride it.** `AftershockChance`
  (CalcOffence:4177-4190) is a flat damage term: `DpsMultiplier × (1 + chance/100)`, gated on
  Slam + not-totem + not-triggered, and skipped when the skill carries its own "Aftershock"
  statSet (Earthquake models its aftershocks as a statSet that already carries its own damage).
  There is no entity, ground-patch, or eruption instance anywhere in the aftershock path — so
  `aftershocks_create_jagged_ground` (JaggedGroundSupportTwo, sup_str.lua:4805) has no consumer.
- **(b) Coverage-share consumption — no clean build exists.** The FlaskUptimeShare analogue fails
  (finding 3: survivability-only consumer; Jagged Ground is a DPS/debuff mechanic). A mod-level
  uptime scaling does not exist either: the two `OnJaggedGround` consumers are flat gated mods
  (`EnemyModifier` DamageTaken INC, ModParser:2631; `AggravateBleedOnHitChance`, :2629) and the
  engine's established lesson is that flags/text conditions cannot be scaled — only explicitly
  computed numeric terms average via approxUptime (Onslaught/Arcane-Surge pattern). The
  established Jagged Ground model is therefore the **user-asserted binary condition**
  (`conditionEnemyOnJaggedGround`, ConfigOptions:2077-2078) — the same pattern as the
  maim/hinder/intimidate check-options — and a ground-coverage simulation (patch area, enemy
  position, patch uptime) is a kind-3 engine mechanic with no confirmed analogue. Left for a
  future ground-sim window; Phase 6 calibrates if/when built.
- **(c) Per-stat verdicts (all five remaining census carriers):**
  - `jagged_ground_effect_+%` (Earthquake constant, 100): the magnitude channel
    `EnemyJaggedGroundMagnitude` (ModParser:814) has zero consumers (inert, re-confirmed).
    Dead-end; stays a genuine counted gap — NOT NoCalc'd (conservative rule: it would change
    numbers if the magnitude channel ever gained a consumer).
  - `skill_jagged_ground_base_duration_ms` (Stampede carrier): Earthquake maps it via its
    per-gem statMap (`skill("duration")`, div 1000); Stampede carries it only as a
    constantStat (act_str.lua:18428) with no statMap and no Duration baseFlag — its jagged
    ground is created *while moving* (Shield-Charge family; no movement model). Mapping it to
    skill duration would be wrong. Dead-end, genuine gap.
  - `aftershocks_create_jagged_ground`: dead-end per (a).
  - `support_consume_X_endurance_charges_on_use` (JaggedGroundSupport, sup_str.lua:4768): no
    consumption machinery exists — `SkillType.SkillConsumesEnduranceChargesOnUse` (172) is set
    on two act_str skills and excluded by this gem, but no Module reads it; the stat name even
    carries a raw "X" placeholder from the data export. And its purpose (enable ground
    creation) has no consumer per (b). Dead-end.
  - `support_create_jagged_ground_if_consumed_endurance_charge` (sup_str.lua:4770): no ground
    model per (b). Dead-end.
  - Already NoCalc'd (wave 7 / flags): `support_jagged_ground_base_duration_ms`,
    `can_create_jagged_ground`, `cannot_create_jagged_ground`. ✓
- **Net:** no code change; the five carriers stay honest counted gaps, the manual condition
  remains the model, and the coverage simulation is a named future window (kind-3).

### Missing entities — mechanics facts (all PoE 2 sources)

- **Splinter (Splinter Totem I/II)**: totem splinters into SMALLER, LESS-EFFECTIVE versions of
  itself after it uses an Attack/Spell; splinters recursively up to a maximum; only ONE totem can
  be splintering at a time; max 1 active totem (poe2db.tw/us/Splinter_Totem_II, mobalytics,
  fextralife). D6 already scored these census stats as constants — value stays lowest, confirmed.
- **Wildshards — REFRAMED, not an entity**: Wildshards I is a support gem, category **Additional
  Projectiles**: "Supported Skills have a 20% chance to fire 8 additional Projectiles in a circle"
  (poe2wiki.net/wiki/Wildshards_I, poe2db.tw). The 2 census wildshard stats may therefore fit the
  EXISTING additional-projectiles channel, not the E2 entity build — verify against local data
  before building anything.
- **Haemocrystals**: support — supported Attacks cannot cause Bleeding; on Hit they CONSUME
  Bleeding to create explosive blood-filled crystals; +2 crystals when consuming Aggravated
  Bleeding; Maximum 20 active; crystals detonate after 1.5 s (PC Gamer preview, 2025-03-27);
  damage = Physical area damage based on a percentage of the EXPECTED DAMAGE OF THE CONSUMED
  BLEEDING (poe2skills.com/support/haemocrystals, poe2db.tw). Shape: E1 consume-event + entity
  with a detonation timer + damage derived from the consumed DoT.
- **Caltrops**: support — supports Ranged Spear Attacks; supported projectiles create Caltrops
  (Hazard tag; maims) when they reach the end of their flight (poe2db.tw/us/Caltrops).
  Trail of Caltrops (lineage skill, Spirit reservation): scatters 3 caltrops on dodge
  (poe2db.tw/Trail_of_Caltrops). Shape: ground-hazard entity spawned by projectile-end events.
- **Toads (Witchtoads)**: Doedre's Undoing support — supported Curse Skills create an area which
  curses enemies and spawns Witchtoads; toads leap at nearby enemies, seek Cursed enemies with
  higher aggression, and explode on hit (Dark Consequences) (poe2db.tw/us/Trigger).
- **Remnants**: lingering objects created by player Skills; walking over one collects it for a
  type-based bonus; they despawn if not collected (poe2wiki.net/wiki/Remnants,
  pathofmuffins.com/mechanics/remnants). Shape: spawn event (E1) + pickup entity + timeout.

### Status change vs. D6/D7

- D7 question 3 (fissure base damage): **answered** (items 1–4 above) — the E2 fissure increment
  is unblocked pending only the count-mapping design decision (item 5).
- D6 entity list: Wildshards reclassified out of the entity track (support-gem channel);
  Haemocrystals/Caltrops/Remnants shape confirmed as E1-event + entity hybrids; Splinter
  constants confirmed.
- No code was written or changed in this window — research + documentation only.

### D12 addendum (same window, second research pass) — remaining externally-resolvable questions

- **Mirage/Trail/Briarpatch (the §3 "dodge-roll design decision" trio) — mechanics sourced**:
  - **Mirage Archer**: Spirit-reservation (60 @ Lv8) Buff/Persistent/Trigger gem — "While active,
    dodge rolling will create a Mirage that uses socketed ranged Attacks for a short duration,
    then vanish"; performing another dodge roll does NOT create a second Mirage (mobalytics
    /database/gems/mirage-archer; fextralife /Combat). Shape: dodge event (E1) + short-lived
    entity casting the socketed skill.
  - **Trail of Caltrops**: Spirit-reservation (30) — "While active, scatters caltrops in your
    wake when you dodge. Scatters 3 caltrops when you dodge"; caltrops carry their own base
    Physical damage ((6–159)–(9–238) at Lv1 per poe2vault), Maim on Hit, Thorns-damage
    modifiers apply (mobalytics/poe2db/poe2vault). Shape: dodge event (E1) + hazard entity.
  - **Briarpatch — CORRECTION: not dodge-related.** Spirit-reservation (30) Buff — "While
    active, a portion of the Physical Attack damage you deal is stored (max 1% @ Lv1). Casting
    a Spell uses the stored damage to create a patch of Thorny Ground that deals Spell damage
    to moving enemies"; Thorny Ground radius 3 m, Limit 1 patch, duration 6 s; Thorns-damage
    modifiers apply to the Spell damage (poe2database.com/gems/briarpatch, poe2db.tw,
    poe2vault). Shape: damage-store accumulator + spell-cast trigger + ground entity — a
    different channel family than the other two.
  - **Dodge Roll base mechanic** (context for all three): default action, no cost, no cooldown,
    NOT a skill — unaffected by modifiers to Skill Speed (mobalytics /guides/dodge-roll-mechanic).
    Related: a "[DNT-UNUSED] Dodge Roll Lingering Illusion" gem drops a Remnant granting a Power
    Charge when the illusion is destroyed (poe2db.tw/us/Dodge_Roll) — ties Remnants to the
    dodge family.
- **Spirit Vessel (plan L1171 "open, blocked by data") — mechanics sourced**: summons a
  Shapeshifting Spirit Vessel Companion that uses COPIES of socketed Bear/Werewolf/Wyvern
  skills; "deals 20% more Damage per different socketed Skill"; quality: Minions have (0–20)%
  more Maximum Life (poe2db.tw/us/Spirit_Vessel, mobalytics, game8). The blocker is unchanged
  (engine calculates nothing for the companion) but the gem semantics are no longer unknown.
- **Molten Fissures (pathofmuffins.com/mechanics/molten-fissures)**: verbatim game keyword
  text — confirms every D12 item-3 fact (any non-Molten-Fissure Slam → Aftershock dealing "the
  Fissure's damage again", spread to intersecting fissures, 0.2 s per-fissure cap). Adds
  nothing on count mapping.

### Questions that still need online research (recorded per user direction, 2026-12-07)

Not resolvable from this environment today; each has a named source to try:

1. **Fissure count → output mapping** (additive aftershock instances vs. enemy-coverage share):
   the only unsourced piece of the E2 fissure increment. Try: the Reddit "guide to molten
   fissures" thread (u/throwaway857482, 1tc9uqv — Reddit is hard-blocked here; USER PASTE of
   the thread text is the reliable route), mobalytics Negron Tech Forge Hammer/Volcanic
   Fissure guide, or in-game observation. Until then: approxUptime-style ponytail.
2. **Per-gem fissure/aftershock damage constants** for each fissure-creating skill (Earthquake
   aftershock 184–666% is the known example; Volcanic Fissure confirmed single-line 63–166%):
   read per-gem from poe2db.tw / exileindex.com / poe2database.com gem pages AT BUILD TIME for
   each gem wired — poe2dat.com is 403 from here.
3. **Phase 6 calibration values** (aggregated multi-slam attack time etc.): per-gem Attack
   Speed/Attack Time lines exist on poe2db gem pages (researchable per gem), but the
   aggregation rule itself needs in-game measurement — web research alone cannot settle it.
4. **Unique variants + rolls for the optimizer** (plan L1287): unique-item data lives on
   poe2db.tw unique pages; large scope, no deadline pressure — research per-unique when the
   optimizer-unique work is scheduled.

Everything else remaining on the backlog is INTERNAL (engine design decisions: E4 buffs→modDB
merge, coverage-model shape; in-game calibration; optimizer perf; Wildshards channel check is
a local-data grep, not web) — no online research applies.

### D12 addendum 2 — Phase 6 marking + analogy-implementation policy (user directive, 2026-12-07)

**Policy**: every remaining item that online research cannot settle is MARKED PHASE 6 and, when
implemented, is to be built **by analogy to a confirmed similar implementation** — copy the
pattern of an existing confirmed mechanic/channel, adapt it, ponytail-mark the guess (ceiling +
upgrade path), and let Phase 6 in-game measurement calibrate the approximation. No item stays
blocked on a "user design decision" any more; the decision is made: analogy-guess now, calibrate
later.

Marked items (non-researchable) and their confirmed analogues to guess from:

| Item | Why not researchable | Confirmed analogue to guess from | Phase 6 calibration target |
|---|---|---|---|
| Fissure count→output mapping (E2 increment, ~17 stats) | Reddit guide blocked here; count semantics not on public pages | `approxESRechargeUptime`/`approxFlaskUptime` config-share pattern (facec3c0a, b1d90841c) + totem count channel (ActiveTotemLimit, SkillStatMap:2683) | coverage share vs slam rate in-game |
| Ground-coverage model (OnJaggedGround / EnemyJaggedGroundMagnitude consumers, ~25-stat track) | shape is an engine-design choice, no public spec — **A2 window (window 11): CLOSED, no clean analogue.** FlaskUptimeShare is survivability-only; flag/text mods cannot be uptime-scaled (engine lesson); the five remaining jagged carriers are documented dead-ends (see A2 focused-window block); the user-asserted `OnJaggedGround` condition remains the model | a future ground-sim window (kind-3: patch area + enemy position + uptime) | patch-coverage share in packs |
| E4 env.buffs→modDB merge for defence reads | engine change, internal | existing mergeBuff routing (CalcPerform:2743-2760) — extend the confirmed path, not a guess | full-suite + score gate (not in-game) |
| Mirage Archer engine model | internal shape — **A3 window (window 11): CLOSED, row obsolete.** The engine model already exists (CalcMirages.lua, complete); the calc invocation is an intentional upstream disable (601768bd1) that we respect. Revisit only when upstream re-enables or the user approves. | — (nothing to build; a parallel approximation would double-count on re-enable) | mirage uptime/damage share via re-enabled CalcMirages |
| Trail of Caltrops engine model | internal shape | dodge trigger + hazard entity; caltrop own-base-damage line confirmed (poe2vault) | caltrop coverage on dodge |
| Briarpatch engine model (CORRECTED: spell-cast, not dodge) | internal shape | ComboStacks accumulator channel (064dcbdb8) for the damage store; Thorny Ground = ground-patch model, Earthquake precedent | store-cap + patch uptime |
| Leech/flask overflow | internal | existing recovery terms (WardRegenRecovery, approxESRechargeUptime, approxFlaskUptime) — **DONE (window 10, A10):** 5 lines → flags; `approxOverflowRecovery` config share adds pool headroom to the survivability `x` term, gated on a life/ward flag (mana parsed, not scored); whole-pool-share guess ponytail'd | overflow behaviour in-game |
| Minion/ally recovery share (window-9 nil intercepts) | **RE-EXAMINED window 10 (A11): confirmed blocked.** The share/redirect majority (3 of 4 lines) references the player's *dynamic* recovery rate (not known at parse time) with no player-recovery→minion channel; minion/ally survivability is unscored, so a modelled share would be inert. The one full-application line is an imperfect fit for the consumed `FlasksApplyToMinion` flag (CalcPerform:2218) — that flag applies *all* flask effects, over-applying to non-recovery effects (Quicksilver speed) | flask-share analogy does not hold (player flask-uptime gating ≠ player-recovery→minion share); window-9 "Life BASE only" was partly inaccurate (minion `LifeRegenPercent`/`LifeOnKill` + the FlasksApplyToMinion path exist) but none hosts a recovery share | needs player/ally recovery-share mechanics + minion survivability scoring first |
| Player-curse duration model (CurseDurationOnSelf) | **RE-EXAMINED window 11 (A12): CLOSED, inert wiring prohibited.** The `self_curse_duration_+%` family (6+ item lines: Loreweave Thiefs Torment ×2, SelfCurseDuration1, Increased/ReducedSelfCurseDurationUniqueShield ×2, KeeperOfTheArc Verisium implicit, CurseSelfDurationPerDevotion) has zero consumers. The player-side `Condition:Cursed` is only set by the ExtraCurse `applyToPlayer` path (CalcPerform:3613-3617) — and **no data source grants "cursed with X" anywhere in src/Data** (the parser patterns ModParser:4623-4626 are dormant), so the player can never become Cursed in current data. The condition is a boolean and `Multiplier:CurseOnSelf` an integer count — neither scales with duration (engine lesson: flags can't be scaled; only numeric bonuses average via approxUptime). Offensive curse duration is already mapped (`base_curse_duration_+%` / `curse_skill_effect_duration_+%` → Duration INC Curse, SkillStatMap:3089-3095) and curse magnitude on self (`curse_effect_on_self_+%` → CurseEffectOnSelf, ModParser:434). The window-9 nil intercept (ModParser:4495) stays — it keeps the lines an honest coverage gap. The D12 analogy ("add duration from gem data") has no gem data to add: no self-curse source exists to carry one. | unblock = a data source granting self-curses, or an engine player-curse uptime sim (re-application semantics + approxUptime share, Onslaught/Arcane-Surge analogue) | curse uptime on self |
| ES-simulation / deflection-per-missing-ES | snapshot pins ES=max (CalcDefence:1470-1471) | expose missing-ES share via the same approximation style — **DONE (window 10, A13):** Guard-line style wired (PerStat EnergyShield div=2N + UseApproximations, half-missing guess ponytail'd); Phase 6 calibrates | deflection value in-game |
| Spirit Vessel companion engine work | engine calculates nothing for companion (plan L1171); semantics now sourced (D12 addendum) | minion model (companion = minion using copies of socketed skills) | companion DPS vs game |
| Haemocrystals / Caltrops-support / Toads / Remnants entity models | engine entity build, internal | E1 consume-event + entity-with-timer shape (shapes sourced D12); detonation timer ≈ Earthquake aftershock delay | entity rates in-game |
| Optimizer perf B1/B2 | internal perf, not mechanics | existing context item-mod sharing path; gate = bit-identical score 1162905.3 | n/a (suite gate, not in-game) |
| Multi-slam aggregated attack time | needs in-game measurement by definition | single-slam attack-time calc (confirmed) | the Phase 6 row itself |

Not marked (resolvable locally or by research, not Phase 6): Wildshards channel check (local
data grep), per-gem aftershock constants (poe2db/exileindex at build time), unique rolls
(poe2db when scheduled).

Supersedes the D10 table row "Fissure (E3 subset) … user answer to the three D7 questions"
(line ~2714): questions answered in D12; count mapping now governed by this policy.

---

## Window D13 — Wildshards channel check (local, per D12's not-marked list): mapped to the existing count channel

D12 reframed Wildshards out of the entity track and left one local check: "the 2 census
wildshard stats may therefore fit the EXISTING additional-projectiles channel — verify against
local data before building anything." Check result, from the repo data:

- **Stats:** Wildshards I/II (`sup_int.lua` `SupportWildshardsPlayer/Two`) carry
  `spell_skill_%_chance_to_fire_8_additional_projectiles_in_nova` (20 / 25); Sione's Temper
  (lineage) carries that stat per wildshard stack plus `gain_X_wildshard_stacks_on_cast`.
- **Channel fit: YES for the count part.** The projectile-count sum in CalcOffence
  (`projBase`, :1501 etc.) already uses the expected-count pattern `2 × TwoAdditional
  ProjectilesChance/100 + SurpassingProjectileChance/100` — a fractional expected count merged
  onto the base ProjectileCount of 1 (`CalcSetup:1054`). Wildshards is the same class with
  multiplier 8: expected addition = chance × 8/100. The precedent for a per-gem multiplier on a
  mapped chance stat already exists: Fireball's alt-quality carries the same stat and its
  parallel quality stat (`spell_skills_fire_2_additional_projectiles_final_chance_%`) is mapped
  (`SkillStatMap:2156`).
- **Geometry does not fit, and does not need to:** "in a circle" (nova) changes hit
  distribution, which the engine never models (every additional projectile counts as a full
  hit for multishot today). Window-A5's "no nova model" verdict stands for geometry only; the
  count channel is live.

**Increment (analogy implementation per the D12 policy):**
- `SkillStatMap.lua`: new entry
  `spell_skill_%_chance_to_fire_8_additional_projectiles_in_nova` →
  `mod("ProjectileCount", "BASE", nil), mult = 0.08` (N% × 8 = expected count, merged onto the
  base of 1; stat-map `mult` machinery, `CalcActiveSkill:101`). Zero CalcOffence edits — the
  stat sums into `projBase` and shows in the Projectile Count breakdown for free.
  Ponytail (in the entry comment): the radial spread may miss the main target; the ceiling is
  the engine's existing multishot convention; upgrade path = a hit-distribution model.
- **Deferred (no model):** Sione's Temper's stack family
  (`gain_X_wildshard_stacks_on_cast`, `..._per_wildshard_stack`) — the stack accumulates until
  the shot fires and resets: a Markov-chain expectation with an unsourced cap assumption.
  Same class as the deferred charge-equilibrium models; not worth a guess now (lineage gem).
- Spec: `TestGemStats_spec.lua` — Wildshards I on Spark adds exactly +1.6 to ProjectileCount
  (delta vs the unlinked base, so the skill's own base count doesn't leak into the assertion).
  Test discovery: `PasteSocketGroup` appends a group and selects it — mainOutput follows the
  selection, so the before/after comparison needs `newBuild()` between pastes (the Combo
  Finisher test's existing pattern).
- Census: support gems with an unmapped stat 289 → **285** (−1: the bare nova stat, covering
  both Wildshards I/II; −3 stale snapshot rows from D8-era fixes that postdate the snapshot —
  `lose_%_of_life_es_and_mana_when_skill_is_used`, `support_steadfast_stun_threshold_+%_final
  _while_channelling`, `sacrifice_%_life_on_skill_use`). Snapshot refreshed (`gem_census/
  sup_now.txt`, run log `census_support_run_d13.log`). Note: `run_sandbox.py`'s ctypes path
  needs Windows `lua51.dll`; in-sandbox the census runs via `luajit` directly
  (`dofile("HeadlessWrapper.lua")` from `src/`, then the census script).
- Check: TestGemStats 4/0/0/0; full suite per the §2 log.

## Window 12 (2026-12-08) — A4 Caltrops BUILT (supersedes the window-11 deferral)

**Decision:** window-11 deferred A4 to a dedicated hazard/ground window ("no honest stat-wiring
shortcut"). Window-12 builds it anyway as a config-gated approximation under the D12 addendum 2
analogy policy (user directive 2026-12-07): non-researchable items get an analogy implementation,
a ponytail ceiling, and Phase 6 calibration. The optimizer objective scores
`CombinedDPS^(1-w) × TotalEHP^w` (BuildOptimizer:26-32), so an offense-side hazard term is
non-inert by construction — the deferral rationale ("no consumer") did not hold for a damage term.

**What was built** (branch build-optimizer, never push without approval):
- `CalcOffence.lua` (+33, after the fissure block): `CaltropsDPS` term. Gate = `actor == env.player`
  + `CaltropsTriggerShare > 0` + `TrailOfCaltropsPlayer` present in `actor.activeSkillList`
  (Thorns pattern). Term = `CombinedDPS × share/100` added to `CombinedDPS`, with a breakdown line.
  The hidden hazard skill is NOT calculated (triggered-skill machinery disabled upstream,
  CalcPerform:4152-4156).
- `ConfigOptions.lua` (+3): `multiplierCaltropsTriggerShare` (countAllowZero, clamp 0–100,
  default 0 = excluded, Combat condition) mirroring `multiplierFissureDamageShare`.
- `SkillStatNoCalc.lua` (+4): `caltrops_on_dodge_X_triggers`, `caltrops_on_dodge_first_trigger_at_%_dodge`,
  `generic_ongoing_trigger_does_not_use_energy`, `trigger_caltrops_at_end_of_projectile_flight` —
  family-consistent with the already-NoCalc'd `caltrops_on_dodge_trigger_interval_%_dodge`. They are
  absorbed into the configured share until a dodge-rate model exists; map them then.

**Semantics recorded** (src/Data/Skills/act_dex.lua:9784/9899): TrailOfCaltropsPlayer = persistent
spirit-reservation buff ("While active, scatters caltrops in your wake when you dodge"; 30 spirit);
TriggeredTrailOfCaltropsPlayer = hidden hazard (weapon physical × baseMultiplier 0.35→6.33 by level,
area 5/8, 8 s duration, max 20 active, maim on hit, `is_hazard`). Trigger template: first scatter at
5% of dodge distance, interval 20%, 3 per dodge (caltrops_on_dodge_* stats).

**Ponytail ceiling:** the share absorbs dodge rate × scatters per dodge × enemy-encounter rate ×
active cap; no dodge-rate or enemy-traffic model exists. Upgrade path = dodge-rate model + hidden
hazard-skill calc (the dedicated hazard window, per the window-11 build path). The term anchors on
the main skill's CombinedDPS, so it assumes weapon-scaling correlation (spell mains with the buff
socketed over-credit — user sets the share per build).

**Verification (all green):**
- TestCaltrops 3/0 (share 0 excluded / 50→100 scales exactly 2× / no-buff negative). Fixture
  lesson: ONE gem per socket group — a group holding two active skills does not socket the first
  (the buff becomes mainSkill, CombinedDPS 0).
- Targeted regressions 31/0 (TestFissures + TestBuffSkills + TestAttacks + TestImpaleExplosion +
  TestCaltrops).
- Full suite 1187/0/0/0 @ 663.3 s, exit=0 (`full_suite_shadow9.log`) — delta vs window-11 (1184)
  = +3 = exactly the TestCaltrops tests, zero regressions.
- Reload check FAILURES 0 (bit-identical fixture dumps; the term is share-gated, default 0).
- Census 405/264 → 402/263 (`gem_census/census_*_window12.log`) — delta = exactly the 4 NoCalc'd
  stats, zero additions.

**Still open after window 12:** A5 Briarpatch (damage-store + ground patch — blocked, A2 coverage
dependency); A6/A7/A8 (D12 entity-model window); the 4 NoCalc'd caltrops stats (map when a
dodge-rate model exists); Phase 6 calibration of the share (in-game measurement).

## Window 13 (2026-12-08) — A5 Briarpatch BUILT (supersedes the window-11/12 deferral); A6/A7/A8 + warcry-echo adjudicated as blockers

**Decision:** the window-11/12 deferral of A5 Briarpatch ("damage-store + ground patch — blocked, A2
coverage dependency") is superseded under the same D12 addendum 2 analogy policy that built A4 (user
directive 2026-12-07: "implementation assumptions aren't bad as long as they're explicitly marked and
can be corrected later"). The optimizer objective scores an offense-side term, so a ground-damage term
is non-inert by construction.

**What was built** (branch build-optimizer, never push without approval):
- `CalcOffence.lua` (+36, after the caltrops block): `ThornyGroundDPS` term. Gate = `actor == env.player`
  + `BriarpatchGroundShare > 0` + `BriarpatchPlayer` present in `actor.activeSkillList` (Thorns/Caltrops
  pattern). Term = `CombinedDPS × share/100` added to `CombinedDPS`, with a breakdown line. The hidden
  ground-patch skill is NOT calculated (triggered-skill machinery disabled upstream, CalcPerform:4152-4156).
- `ConfigOptions.lua` (+3): `multiplierBriarpatchGroundShare` (countAllowZero, clamp 0–100, default 0 =
  excluded, Combat condition) mirroring `multiplierCaltropsTriggerShare`.
- `SkillStatNoCalc.lua` (+4): `base_briarpatch_ground_limit`, `briarpatch_ground_creation_delay_ms`,
  `briarpatch_maximum_stored_physical_damage`, `briarpatch_stores_permyriad_of_physical_damage_dealt` —
  all confirmed inert (zero consumers in Modules/SkillStatMap/StatDescriptions). Absorbed into the
  configured share until a ground-patch model exists; map them then.

**Semantics recorded** (src/Data/Skills/act_str.lua:2013, briarpatch.lua stat descriptions):
BriarpatchPlayer = persistent spirit-reservation buff (30 spirit). "While active, a portion of the
Physical Attack damage you deal is stored" (briarpatch_stores_permyriad_of_physical_damage_dealt = 1% at
gem 1, capped at briarpatch_maximum_stored_physical_damage). "Casting a Spell uses the stored damage to
create a patch of Thorny Ground that deals Spell damage to moving enemies" (base_skill_effect_duration
6 s, one patch per briarpatch_ground_creation_delay_ms 8 s, base_briarpatch_ground_limit 1 active patch,
radius 3 m). Thorns damage modifiers apply to the Spell damage (existing thorns re-flag).

**Ponytail ceiling:** the share absorbs store rate × cap effect × patch uptime (6 s / 8 s = 75%) ×
enemy coverage × moving-enemy share. The damage base is assumed to correlate with the main skill's
CombinedDPS — Thorny Ground deals Spell damage drawn from stored Physical Attack damage, so spell/attack
mix builds need a per-build share (a spell main over-credits, an attack main under-credits). Phase 6
calibration (in-game measurement). Upgrade path = ground-patch model + enemy-coverage simulation (A2/A5
build path).

**Verification (all green):**
- TestBriarpatch 3/0 (share 0 excluded / 50→100 scales exactly 2× / no-buff negative).
- Targeted regressions: TestCaltrops 3/0, TestFissures 3/0.
- Full suite 1190/0/0/0 @ 670.3 s, exit=0 (`window13/full_suite_window13.log`) — delta vs window-12
  (1187) = +3 = exactly the TestBriarpatch tests, zero regressions.
- Reload check FAILURES 0 (bit-identical fixture dumps; the term is share-gated, default 0).
- Census 402/263 → 398/263 (`gem_census/census_*_window13.log`) — delta = exactly the 4 NoCalc'd
  briarpatch stats, zero additions; support census unchanged.

**A6/A7/A8 + warcry-echo adjudicated as BLOCKERS** (investigated 2026-12-08; no config-share channel):
- **A6 Toads** (`spawn_doedre_toads_on_cursed_ground`, DoedresUndoingSupport): spawns Witchtoads —
  minion entities that "leap at enemies ... exploding the Witchtoad" for spell damage (sup_int.lua:3095,
  triggered_chaos_frog_explosion). Needs a minion/entity + cursed-ground model; the support stat is a
  spawn flag with no damage channel.
- **A7 Haemocrystals** (`consume_bleed_to_create_X_haemocrystals` et al., HaemocrystalsSupport):
  "Haemocrystals deal Damage equal to N% of the highest expected remaining Damage of the Consumed
  Bleeding" (triggered_haemocrystals.lua) and "explode after X seconds". The damage is bleed-derived and
  CONSUMPTION-based — consuming the bleed ends its DoT — so an additive share proxy over-credits (the
  consumed bleed is still counted). CombinedDPS is hit-based (baseDPS + impale/fissure bursts) while
  BleedDPS is a separate DoT; the damage stat sits on a hidden triggered skill (machinery disabled).
  A faithful model needs bleed-consumption + explosion + remaining-bleed tracking.
- **A8 Remnants** (grim/mana/ward remnant stats): recovery orbs (life/mana/ward spawned on kill/crit/
  minion-death) — a recovery/orb model, the same blocker as leech/flask-overflow. No damage channel
  (`base_deal_no_damage_over_time` is a suppression flag).
- **Warcry-echo** (`support_echoing_cry_warcry_monster_power_+%_final`, EchoingCrySupport): the census
  stat is a debuff magnitude; warcries are buff/debuff skills with no damage channel, and the echo
  (base_warcry_echo_X_times = 2) repeats them. No repeat-damage model applies.

**Phase 2 / Phase 3 closure state after window 13:** the deferred gem families are now fully
adjudicated — A4 Caltrops + A5 Briarpatch built (config-share approximations, Phase 6 calibration),
A6/A7/A8 + warcry-echo documented as model blockers. The remaining census (398 active / 263 support)
is dominated by stats with no engine channel, plus the timing / knockback / ward-recovery / skill-limit
families — each a documented model blocker, not a wiring shortcut. Phase 3 item 6 (Thorns/Presence) now
has all its offence-side pieces built (Thorns + Presence-Ignited-Ground + the Briarpatch ground share).
Remaining Phase 3 dependants (item 3 leech/flask-overflow recovery models; item 5 block/stun/parry
survivability score) need models that do not exist yet.

### Window 14 (2026-12-08) — A7 Haemocrystals build attempt CLOSED as blocker; 3 stats NoCalc'd

**A7 Haemocrystals** was attempted as a config-share build (the A4/A5 pattern) anchoring on the
supported skill's own `output.BleedDPS`, gated on `SkillType.SupportedByHaemoCrystals` + a
`HaemocrystalDamageShare` config (default 0). The term was **reverted**: the anchor is
structurally zero. Empirical proof (spec harness): a bleeding Punch (`10% chance to inflict
Bleeding on Hit` custom mod) yields `BleedDPS = 0.35`; socketing Haemocrystals into the same
group drops it to **nil** — the support's `cannot_cause_bleeding` stat maps to the `CannotBleed`
flag (`src/Data/SkillStatMap.lua:1793`) and propagates to the supported skill, which is exactly
the gem's stated semantics ("Skill Gems Supported by this Gem Cannot themselves cause Bleeding").
The consumed bleed therefore must come from a **cross-skill bleed pool** that the engine does not
model (`TotalBleedDPS` is never assigned; `CombinedDPS` is hit-based, `BleedDPS` a separate DoT).
This refines the window-13 adjudication with the mechanistic cause. Faithful model = bleed-
consumption + explosion + remaining-bleed tracking across skills; upgrade path unchanged.

**3 support stats NoCalc'd** (`src/Data/SkillStatNoCalc.lua`) — the crystal count/cap family,
honest classification with no event model (caltrops precedent): `consume_bleed_to_create_X_haemocrystals`,
`haemocrystals_X_additional_crystals_on_consuming_aggravated_bleed`,
`support_haemocrystals_maximum_allowed_crystals`. The `cannot_cause_bleeding` stat stays mapped
(it is a real flag consumed by the ailment gate).

- Census **263 → 260** support (delta = exactly the 3 NoCalc'd stats, zero additions).
- No CalcOffence / ConfigOptions change ships (the share term never fires); tree otherwise clean.

### Window 14 addendum — Task #4 residual check (Phase 3 items 3 & 5 vs the EHP-scored objective)

Residual check against the current code, 2026-12-08. Two plan-doc statements are stale; the remainder
is model upgrades and event-model blockers, not wiring gaps.

- **Item 3 (recovery in the survivability score).** The "Still open: Energy Shield recharge, mana and
  runic ward are not in R" line is stale. `recoveryRate` (BuildOptimizer.lua) now counts: Life/ES regen
  net of degeneration incl. recoup, leech (Life+ES), on-hit recovery (Life+ES), **WardRegenRecovery**
  (runic ward, window 7), **ES/Life recharge** at `ESRechargeUptimeShare` (window 7, default 0 =
  excluded), flask recovery at `FlaskUptimeShare` (default 0), and overflow headroom at
  `OverflowRecoveryShare`. Mana stays out **by design** ("mana is not a survivability pool"). The true
  remainders are Phase 6 model upgrades: flask/recharge uptime derived from a charge-generation /
  damage-taken-timeline model the engine lacks, and the horizon as a survival simulation instead of a
  fixed seconds count.
- **Item 5 (Guard, block, stun, parry).** The "The optimizer doesn't score defence yet" note is stale —
  the optimizer scores survivability (TotalEHP x the recovery term; `survivability` weight +
  `recoveryHorizon`). Modelled now: Guard (`sharedGuardAbsorb`, largest source only), Block
  (BlockChance/Max/Spell/Projectile/OverCap), stun threshold (Life/ES/Mana-based), Parry (config +
  enemy debuff), Avoid Death from Hits (approx, capped 99), and dodge roll (config condition). The true
  remainders are event-model blockers with no PoB event rate: Armour Break, Guard from sacrificed life /
  life-flask-based Guard, Thorns on Stun + retaliation cooldowns, and Stun/Freeze/Heavy-Stun rates.

Verdict: no buildable wiring gap remains in items 3/5; both reduce to Phase 6 calibration or to models
that do not exist yet.

## Engine E1 sixth increment (D-014 increment 2, 2026-12-08) — on-block charge family + Wing Blast on-stun wiring (supersedes the D3 deferral)

**Shipped** (feat commit):
- `src/Modules/CalcPerform.lua` — `approxRates` gains `blocks` = configured enemy hits on you ×
  `BlockChance / 100`, the same shape as the energy-on-block rate in CalcTriggers
  (`ApproxEnemyHitsOnYouPerSecond × BlockChance/100`); no new config knob. `approxCharges/sources()`
  reads the new `kind.."ChargeOnBlockChance"` channel off the skill's merged view (gem + item sources
  counted exactly once — the window-14 double-count lesson) × `rates.blocks`; breakdown line
  "from blocks".
- `src/Data/SkillStatMap.lua` — `igneous_shield_gain_endurance_charge_on_block` (Magma Barrier's
  Ignores the Shield; the gem carries no % variant) → `EnduranceChargeOnBlockChance` BASE. A valueless
  flag stat carries statValue 1, so the group `mult = 100` turns it into the every-block-event channel
  value (see the spec lesson below).
- `src/Modules/ModParser.lua` — `(%d+)%% chance to gain an endurance charge when you block` (Descent
  Shield 50%, unique helmet 20%) → `EnduranceChargeOnBlockChance` BASE; the two stale `{nil, rest}`
  ModCache entries (20%/50% variants) deleted. Pattern lowercase — `scan` lowercases before `find`.
- `src/Data/SkillStatMap.lua` — `wing_blast_chance_to_gain_power_charge_on_stun_%` →
  `PowerChargeOnHeavyStunChance` BASE, riding `rates.stuns` (the D3 heavy-stun rate; "on stun" *is*
  heavy stun). No "non-unique enemy" qualifier, so no enemy-type Condition (unlike Enduring Impact).

**Wing Blast wiring — the D3 deferral resolved as its second option** (Wing Blast-as-main-skill): the
spec pastes Wing Blast as the main skill, so the merged-view read sees its stat. The honest caveat:
Wing Blast's own -100% "hit damage stun multiplier" constant maps to `EnemyHeavyStunBuildup` MORE
(SkillStatMap) and zeroes the buildup share — `rates.stuns` is 0 for a Wing Blast build, so the on-stun
term is structurally zero (D-014: structurally-zero stays zero). In game the charge comes from stunning
an enemy Primed for Heavy Stun, which the engine does not model; upgrade path = the primed-enemy event
model (D-014 event loop). The spec locks the structural zero.

**Block-rate caveat:** `rates.blocks` reads the *configured* enemy-hits-on-you × block chance — a block
event rate, not a timeline; a build blocking more than the configured hit share overstates it. Upgrade
path = the entity/enemy-location foundations (D-014).

**Spec lesson (mergeStatSet value precedence):** for a named mod entry, `mergeStatSet`
(CalcActiveSkill.lua) computes `statValue × (map.mult or 1) × scalar / (map.div or 1) + (map.base or 0)`
— the mod's own `value` argument is dropped in that branch. A constant must go through the group
`mult`/`div`/`base` fields (or `nil` + a statValue-carrying stat, the D2/D3 convention). The first
draft passed 100 as the mod value and silently read the flag stat's statValue 1.

**Remaining charge-gain families (after this increment):** combo-spend ×1 (spend-event rate);
perfect-timing hit ×1 (timing-window model); enemy-type-conditioned ×6 (enemy-type Condition channel).
On-stun Wing Blast and on-block are built (Wing Blast structurally zero pending the primed-enemy model).
