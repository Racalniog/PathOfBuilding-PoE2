# Census 2026-12-17 (G0)

Fresh G0 census at fork HEAD `5fc0990d5` (branch `build-optimizer`) and `upstream/dev`
`3d6df1a66` (release 0.26.0). Supersedes the December re-measure in
[calculationGapsPlan.md](../../../archive/calculationGapsPlan.md) whose raw outputs were never kept
in the repo; the numbers below are the reference for the Phase U merge gate.

## Reproduce

- Fork: `python src/OptimizeBuild.py --gaps <out.tsv>` (same file, `--gaps --selftest`).
- Upstream: `git worktree add --detach <wt> upstream/dev`, copy `src/CalcGaps.lua` in, then
  `python src/run_census.py <wt>/src <out.tsv>` (upstream has no `--gaps` flag and no
  `Modules/BuildOptimizer`; the census file guards both).
- Dead mods: `python src/OptimizeBuild.py --deadmods [out.tsv]` (`--deadmods --selftest`).

## Unreadable modifier lines (gaps-fork.tsv / gaps-upstream.tsv)

Fork `--gaps` reported 1,367 lines; 34 of them are not modifiers (26 "Grants Skill: …",
7 "Select …", 1 "Enables a set of passives" — tree mechanics, tracked under G5). The census
now skips them: **fork 1,333 instances / 825 templates**, **upstream 1,746 / 1,012**.

| Mechanic | Fork lines | Fork templates |
|---|---:|---:|
| Other | 570 | 336 |
| On kill, on hit, triggers | 186 | 126 |
| Recovery, leech, regeneration | 134 | 95 |
| Ailments | 130 | 90 |
| Charges | 87 | 53 |
| Stun, block, parry, Guard | 58 | 30 |
| Minions, companions, totems | 49 | 40 |
| Spirit, reservation, auras, Presence | 42 | 36 |
| Movement, sprint, dodge roll | 28 | 18 |
| Curses, marks, exposure | 22 | 16 |
| Ground surfaces | 13 | 10 |
| Flasks, charms | 10 | 10 |
| Infusion / Archon | 3 | 3 |
| Thorns | 1 | 1 |
| **Total** | **1,333** | **825** |

## Cross-probe (template-level set ops, `OptimizeBuild.py normalise` key)

- Upstream closes **241** fork lines (125 templates; 179 of them tree lines).
- We read **579** of upstream's 1,746 lines.
- Residual (upstream lines our parser also can't read): **1,167 lines / 700 templates** —
  affix 182, ascendancy 141, keystone 16, notable 289, small passive 195, rune 90, unique 254.

December record for comparison: closed 215/104, we-read 400, residual 1,344/821 — measured from
the reviewer's scratchpad copies (fork portable copy skipped only the 24 tree "Grants Skill"
lines, 1,343; its raw tsvs were not kept). Deltas are expected: the fork census is refined
(−34 lines), upstream +2, and the probe key is documented here.

## Dead-mod census (dead-mods.tsv)

ModStore query methods wrapped (Sum/More/Flag/Override/List/Tabulate/Max/Combine/
SumPositiveValues/SumNegativeValues/HasMod/GetStat, every registered class — ModDB/ModList
carry their own copies), the 5.0 proof-harness fixtures replayed through a busted stub, and the
recorded name strings diffed against the universe: **1,130 names** (980 in ModCache — matching
the plan's static-scan count — 474 in `modNameList`, 324 both). 2,329 name strings recorded.

**322 dead candidates, covering 939 ModCache lines.** Top by covered lines: TotemPlacementSpeed
(36), WarcrySpeed (36), FlaskRecovery (30), FlaskLifeRecovery (27), FlaskCharges (25), All (24),
EvasionAndEnergyShield (23), ArmourAndEnergyShield (22), ExplodeMod (14), SlowPotency (12).

Plan candidates (calculationGapsPlan.md static scan): ExplodeMod, ManaCostAsPhysical,
TrapDuration → dead candidates; PhysicalDamageTakenFromAttacks, FreezeThreshold,
LowManaPercentage, LifeCostEfficiency → queried during the fixtures (alive). The static scan's
noise is real; the runtime census separates the two groups.

A dead name is a candidate, not a verdict: names built at run time (attribute pairs,
`damageType.."DamageGainAs"..`) never appear as literals, and `GetStat` stat names count as
queries (errs towards fewer dead names).

## Checks

- `--gaps --selftest` ok; `--deadmods --selftest` ok (wrap records, universe extraction finds
  known names, dead-set computation).
- Planted-name check: a name added to `modNameList` with no consumer appears in the dead list
  (planted run: universe 1,131 / dead 323, `CensusPlantedName` present — exactly +1 on both).
- Template parity: the census Lua `template()` matches `OptimizeBuild.py normalise` (825 = 825
  on the refined fork tsv).
- Harness spec under busted 5/0/0/0 (302s); full suite 1379/0/0/0 exit=0 (2291.6s).

## Post-merge census (2026-12-17, merged tree `43ddd6bee`)

Run in the `PoB2-sync-1.0` worktree (same `src` as `build-optimizer` `ce3b38f4d`):
`python src/OptimizeBuild.py --gaps gaps_merged.tsv`.

- **1,307 unreadable lines / 797 templates**: unique 304, notable 292, affix 225, small passive 198,
  ascendancy 159, rune 113, keystone 16.
- The fork's parser reads 462 of upstream's 1,746 unreadable lines. The pre-merge residual
  estimate (1,167 / 700) came from template set operations and was low.
- **merge-regressions.tsv (50 lines)**, two checks:
  - `upstream-read` (23 lines, 20 templates): the template is unreadable now but absent from
    `gaps_upstream.tsv`.
  - `fork-read` (27 lines): the exact line text occurs in the fork's data at `d9afca99f` (`src/Data`,
    `src/TreeData/1_0`), is absent from `gaps_fork.tsv`, and is unreadable now.

  Both are candidates: a line can also move between sources.
- Gem censuses (`AIProgressFolder/…/gem_census/run.py`, `run_active.py`, main tree): 397 support and
  868 active stat names with no calculation and not in `SkillStatNoCalc` (8 Dec: 263 / 402).
- Dead mods (`python src/OptimizeBuild.py --deadmods`, same worktree): **331 candidates over 991
  ModCache lines** (universe 1,155 names); [dead-mods_merged.tsv](dead-mods_merged.tsv). New since
  the merge: 13 names, including `GuardFromLifeFlaskRecovery`, `GuardMaximumBasedOnEnergyShield`,
  `DecayInflicted`, `PlayerHasNightguard`, `DodgeRollDistance` and `DodgeRollSpeed`. These are
  upstream features the 5.0 fixtures don't exercise, so treat them as fixture gaps until checked.
