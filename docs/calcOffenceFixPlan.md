# CalcOffence review: implementation plan

Status: **in progress.** Written 2026-12-14 from the review of the offence calculation on
`build-optimizer` @ `3b5bd59eb`. Phases 0–3 landed (U1 port, B1–B7, F3–F5, re-baseline D-039);
Phase 4 batches A (L1–L5), B (L6/L10/L11/L12), C (L13/L15/L16) and D (L8/L17/L18) landed;
**L14 is held pending a game-rule ruling** (D-042), **L19 is blocked on F1** (D-043); U3
(Phase 5) is blocked on gate G5. Live progress: the decisions log `docs/phase-decisions.md`
(D-034…D-043).

This plan turns that review into increments you can verify one at a time. It covers:

- 13 confirmed defects in `src/Modules/CalcOffence.lua`: 6 in fork code, 7 inherited from upstream.
- The upstream fixes the fork hasn't pulled in yet.
- 19 low-severity items.

Each item ID (U1, B3, F2, L7, …) is one increment, with its own commit, spec and evidence.

All line numbers refer to `3b5bd59eb`. They drift as soon as Phase 1 lands, so locate code by the
quoted snippet, not by the number.

## Contents

1. [Baseline facts](#1-baseline-facts)
2. [Working rules for every item](#2-working-rules-for-every-item)
3. [Order of work](#3-order-of-work)
4. [Phase 0: baseline](#4-phase-0-baseline)
5. [Phase 1: upstream fixes (U1, U2)](#5-phase-1-upstream-fixes)
6. [Phase 2: upstream-origin calculation bugs (B1–B7)](#6-phase-2-upstream-origin-calculation-bugs)
7. [Phase 3: fork model fixes (F1–F5)](#7-phase-3-fork-model-fixes)
8. [Phase 4: low-severity batch (L1–L19)](#8-phase-4-low-severity-batch)
9. [Phase 5: full upstream sync (U3)](#9-phase-5-full-upstream-sync)
10. [Re-baselining the optimizer](#10-re-baselining-the-optimizer)
11. [Decision gates](#11-decision-gates)
12. [Traceability: review finding to plan item](#12-traceability)
13. [Bugs worth reporting upstream](#13-bugs-worth-reporting-upstream)

---

## 1. Baseline facts

| | |
|---|---|
| Fork branch | `build-optimizer` @ `3b5bd59eb` |
| Merge base with upstream | `97b8e1d340` (2026-12-02) |
| `upstream/dev` at review time | `868135ae4` (2026-12-12), 109 commits ahead of the merge base, 15 of them touch `CalcOffence.lua` |
| Fork diff in `CalcOffence.lua` | 618 insertions, 18 deletions against the merge base |

**How the review was done.** Five reviewers each read one section of the file in full. I read the
fork's own diff separately, then re-checked every finding below against the code. Three findings
were confirmed by running test builds through the spec engine (§2 shows how to rerun them):

| Probe | Setup | Result at `3b5bd59eb` |
|---|---|---|
| Impale | One `Marauding Mace` ("100% increased critical hit chance"), the weapon-granted Mace Strike, custom mods `your hits can't be evaded` and `100% chance to Impale Enemies on Hit` | TotalDPS 26.9, **ImpaleDPS 53.8**, ImpaleStacks 20, PhysicalStoredCombinedAvg 74.25. With `multiplierImpaleExplosionShare = 100` and `conditionEnemyPoisoned`: **ImpaleExplosionDamage 2**, ImpaleExplosionDPS 2.9 |
| Inevitable Crits, dual wield | Two identical maces as above, `skillId:MeleeMaceMacePlayer Mace Strike 20/0  1`, custom mod `Inevitable Critical Hits` | **MainHand.CritMultiplier 1.20, OffHand.CritMultiplier 1.04** |
| Barrage | `Warmonger Bow`, `Ice Shot 20/0  1`, then `Barrage 20/0  1` (the `TestSkills` setup) | BarrageRepeats 2, BarrageRepeatDamage mod 0.5, **DPS 29.627 → 29.923 (×1.01)** |

**Dropped as false positives after checking:**

- "Infernal Cry's `NumInfernalEmpowers` is never produced." It is: `CalcPerform.lua:3263` builds the
  name dynamically as `"Num"..warcryName.."Empowers"`.
- "`AftershockChance` reads `skillCfg`, which has no weapon flags." `skillCfg.flags` includes
  `weapon1Flags`, which `CalcActiveSkill.lua:571` sets before the config is built at line 748.

---

## 2. Working rules for every item

These are the `AGENTS.md` standing rules, applied to this plan.

- **Upstream first.** Before starting an item, run `git fetch upstream`, then
  `git log 868135ae4..upstream/dev -- <files the item touches>`. If upstream has fixed it since,
  port that fix instead and record the upstream sha in the decisions log. Never push to upstream.
- **Verify triple** (from the "Verification tooling" section of `docs/archive/phase3-plan.md`):
  - Full spec suite green: `AIProgressFolder/PathOfBuilding-PoE2/window16/full_suite.sh` (sed the
    window number). For targeted runs:
    `python -I ~/.claude/pob-tools/runspecs.py . <SpecName>` from the repo root.
  - `AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/reload_check_driver.py`
    reports `FAILURES 0` and bit-identical output.
  - The census delta (`AIProgressFolder/PathOfBuilding-PoE2/gem_census/run_active.py` / `run.py`)
    equals exactly the stats the item touches. Each item below states its expected delta; it is 0
    unless noted.
- **Definition of done:** the verify triple, plus a minimal optimizer run that reaches the changed
  code path (charter rule), plus a decisions-log entry (`docs/phase-decisions.md`; the last entry is
  D-031). Every item that changes ranking-relevant numbers gets an entry, even a pure bug fix, so
  optimizer comparisons across the change stay explainable.
- **Approximations** carry a `ponytail:` comment naming the ceiling and the upgrade path. Stats
  referenced by a ponytail stay out of `SkillStatNoCalc.lua`.
- **Line endings are mixed per file.** Preserve each file's own, and make sure every edit anchor
  matches exactly once.
- **Probe specs live outside the repo.** Write them in a scratch folder and run them from `src/`:

  ```
  python -I -c "import sys; sys.path.insert(0,'.'); sys.dont_write_bytecode=True; import OptimizeBuild as o; sys.exit(o.run(sys.argv[1], [sys.argv[2]]))" C:/Users/Krallo/.claude/pob-tools/specrun.lua <absolute path to probe_spec.lua>
  ```

  `print` works inside `it` blocks. Gotchas:
  - A skill name that doesn't resolve silently leaves the main skill on unarmed.
  - With a single one-hand mace, use the weapon-granted group; `MeleeMaceMacePlayer` is the
    dual-mace variant.
  - Ammo gems put the ammo-loading skill first.
- **Parser changes** follow the `0caa77e9b` template: parser fix, spec, then update the affected
  `ModCache.lua` literals in place with the fresh parse output. The local `REGENERATE_MOD_CACHE`
  run fails headless (`docs/archive/calculationGapsPlan.md`, D11 entry).

---

## 3. Order of work

| Phase | Items | Depends on | Size | Gate |
|---|---|---|---|---|
| 0 | Baseline numbers | none | S | none |
| 1 | U1 cherry-picks, U2 duplicate implementations | Phase 0 | M | none |
| 2 | B1, B2, B3, B4, B5, B5b, B6, B7 | U1 (B2 and B5 sit on code that U1 rewrites) | M overall, each S | none |
| 3 | F1a → F1b, F2, F3, F4, F5 | Phase 2 (B5 changes the impale chance F1 builds on); F1 and F2 also need U3 | L | G1, G2, G3 |
| 4 | L1–L19 | Phases 2–3 where noted | M | G4 for L8 |
| 5 | U3 full upstream sync (= [forwardPlan.md](forwardPlan.md) Phase U) | Phases 1–2 merged; runs **before F1 and F2** | L, own window | G5 |

S is under an hour, M is about half a day, L is one to two days. Items inside a phase are
independent unless noted, so they can run in parallel worktrees. Commit each item separately.

**Order change (G5):** run Phase 5 between Phase 2 and Phase 3. F1 needs the official 1.0 impale
constants and stat names, and F2 needs the 1.0 ModCache lines; both arrive with upstream's 1.0
export. F3, F4 and F5 don't depend on it and can start before the sync.

---

## 4. Phase 0: baseline

1. Run the full suite and save the log. Note the known stand-in failures, so later runs compare
   against this baseline rather than against zero.
2. Run the reload check and the active and support census. Keep the outputs as `*.pre-review.txt`
   next to the existing `baseline.txt`.
3. Turn the three probes in §1 into specs written to fail in the bug's direction, and keep them
   outside the repo. They are the "before" values; each one becomes the regression spec of
   B1, B2 and F1.
4. Run the optimizer reference sweep used for `docs/buildOptimizerRuns.md`, so the ranking shifts
   in §10 can be measured.

---

## 5. Phase 1: upstream fixes

### U1: Cherry-pick the small upstream fixes (M)

Run `git cherry-pick -x <sha>` one at a time, oldest first. Run the targeted specs after each pick
and the full suite after the batch. Each pick brings its own upstream spec. Log every port in the
decisions log with its upstream sha.

| Commit | Subject | Applies to `3b5bd59eb` | What it fixes in the fork |
|---|---|---|---|
| `1800996dd` | Fix some incorrect :More() calls | cleanly | Four `skillModList:More("MORE", cfg, …)` calls at [2779](../src/Modules/CalcOffence.lua#L2779), [2780](../src/Modules/CalcOffence.lua#L2780), [3161](../src/Modules/CalcOffence.lua#L3161), [4092](../src/Modules/CalcOffence.lua#L4092) (plus one in CalcDefence). The string `"MORE"` lands where the config belongs, so flagged or skill-scoped MORE accuracy and crit-damage mods are dropped. This is latent today, because every such mod in the data is flag-free. |
| `6a928bf19` | Fix Inevitable Crits for 1.0 | cleanly | Replaces the old 70/40/10 re-roll table with `data.inevitableCritDamageBonusPerReroll` (adds a `Misc.lua` constant and the miscdata export script). B2 then tags the rewritten `NewMod`. |
| `2c245cc86` | Fix Inspiring Ally permanently tagging the player's skill as CreatesCompanion | cleanly | Line [887](../src/Modules/CalcOffence.lua#L887) writes into `skillTypes`, which a shallow copy shares with the skill. Same bug class as B5. |
| `88c7846c4` | Fix accuracy breakdown crash | cleanly | A nil buffer in the accuracy breakdown. |
| `f7b989f58` | Support Companion Revival Time | cleanly | Adds `CompanionRevivalTimeBase`. |
| `a8a41a2a5` | Keep temporary Armour Break local to each calculation | 3-way merge | `enemyDB:ReplaceMod` lets the Armour override leak between calculations. |
| `2b40290c4` | Support Withering Disintegration | 3-way merge | Adds the `DealNoDamageOverTime` gates across the DoT code, plus CalcPerform, ModParser and TestDebuffs changes. |

After U1, rerun the Inevitable probe. It must still show MH ≠ OH, because upstream did not fix the
per-hand compounding; B2 does that.

### U2: Resolve the two duplicate implementations (S)

The fork and upstream implemented the same two things separately. Take upstream's version of each.

**Critical Weakness (`5bd7b0bfe`).**

1. Cherry-pick it. Resolve the crit block by taking upstream's hunk: the enemy's `SelfCritChance`
   BASE is added after scaling, and a `+ N (Critical Weakness)` breakdown line is added.
2. Take upstream's ConfigOptions entry (`countAllowZero`, `SelfCritChance`).
3. Delete the fork's version: the `AddedCritChance` line at
   [3981](../src/Modules/CalcOffence.lua#L3981) and the `AddedCritChance` config mod at
   `ConfigOptions.lua:2159–2161`. Nothing else reads `AddedCritChance`.
4. This also fixes the fork's missing breakdown line, where the crit-chance total didn't match its
   factors.

**Totem limit (`99244eb31`).**

1. Cherry-pick it and take upstream's
   `Sum("BASE", …) * calcLib.mod(skillModList, skillCfg, "ActiveTotemLimit")` at both sites,
   [2004](../src/Modules/CalcOffence.lua#L2004) and [5406](../src/Modules/CalcOffence.lua#L5406).
2. Drop the fork's `More(skillCfg, "ActiveTotemLimit", "ActiveBallistaLimit")`.
3. Upstream's version also counts "increased" mods. "Your Totem Limit is doubled" parses to
   `ActiveTotemLimit MORE 100` (`ModParser.lua:5011`), so it is still covered.

Census delta: 0 for both. Specs: upstream's TestDebuffs and TestItemMods cases come with the picks.

---

## 6. Phase 2: upstream-origin calculation bugs

All of these are still present on `upstream/dev`, so each is also worth reporting upstream (§13).

### B1: Barrage and crossbow sequential bolts use the wrong DPS units (S · high for affected builds)

**Where:** [1123–1137](../src/Modules/CalcOffence.lua#L1123): the `NewMod("DPS", "MORE", …)` calls
at 1127 and 1134.

**Problem:**

- `MORE` takes a percent (`ModDB.lua:233` computes `1 + value/100`). The Barrage branch passes the
  multiplier `(1 + R) × m`, so 2 repeats at 50% give `MORE 1.5`, i.e. ×1.015.
- That formula also applies the repeat penalty to the first projectile. The stat
  `empower_barrage_damage_-%_final_with_repeated_projectiles` applies to repeats only.
- The crossbow branch passes the projectile count (3 bolts give ×1.03), while the attack-time
  penalty per extra bolt is applied in full.
- Evidence: the Barrage probe, ×1.01.

**Fix:**

- Barrage branch: `NewMod("DPS", "MORE", R * calcLib.mod(skillModList, skillCfg, "BarrageRepeatDamage") * 100, "Barrage Repeats")`. That gives a per-use multiplier of 1 + R·m.
- Crossbow branch: `NewMod("DPS", "MORE", additionalProjectiles * 100, "Barrage Repeats")`, reusing
  the `additionalProjectiles` already computed for the attack-time penalty.
- Add a `ponytail:` to the Barrage branch: Barrage empowers the next attack and has a cooldown
  (`empower_barrage_cooldown_%of_attack_time`, unmapped), so the multiplier assumes every attack is
  empowered. Upgrade path: an uptime factor from Barrage's cast time and cooldown, like the warcry
  `ExertedAttackUptimeRatio` block at [3836](../src/Modules/CalcOffence.lua#L3836).

**Specs:**

- `TestSkills` "Test Barrage only repeats Barrageable skills": replace `assert.True(TotalDPS > iceShotDPS)` with `near(ratio, 1 + R·m)`, which is 2.0 for the test setup.
- New crossbow case: a crossbow, `Armour Piercing Rounds 20/0  1` with the bolt part as main
  (`mainActiveSkill`), and "Skills fire 2 additional Projectiles". Expect the DPS ratio to be
  3 / (the attack-time ratio).

**Ripple:** bow Barrage and multi-bolt crossbow builds rise by up to about 2–3×.

### B2: Per-hand modifiers compound across the main- and off-hand passes (S · medium)

**Where:**

| Line | Modifier |
|---|---|
| [4025](../src/Modules/CalcOffence.lua#L4025) | Inevitable Crits, less Critical Damage Bonus (U1's `6a928bf19` rewrites this block; tag the new line) |
| [4120](../src/Modules/CalcOffence.lua#L4120) | Bifurcate, more crit damage bonus |
| [3775](../src/Modules/CalcOffence.lua#L3775) | Ruthless, "Only Ruthless Blows" `DPS MORE` (MAX mode) |
| [3782](../src/Modules/CalcOffence.lua#L3782) | Ruthless, `EnemyHeavyStunBuildup MORE` |

**Problem:** each `NewMod` goes into the shared `skillModList` inside
`for _, pass in ipairs(passList)`, so the off-hand pass also applies the main hand's copy. Evidence:
the Inevitable probe (MH 1.20, OH 1.04 with identical weapons).

**Fix:**

- Lines 4025, 4120 and 3782: reuse the precedent at
  [2841](../src/Modules/CalcOffence.lua#L2841), `local handCondition = (pass.label == "Off Hand") and "OffHandAttack" or "MainHandAttack"`.
  - When `isAttack`, add the tag `{ type = "Condition", var = handCondition }`. The pass configs
    carry `MainHandAttack`/`OffHandAttack` in their `skillCond` (`CalcActiveSkill.lua:763/768`).
  - For non-attacks, add no tag; there is only one pass.
  - The readers use the pass config (4092 for `CritMultiplier`, 5767 for `EnemyHeavyStunBuildup`),
    so the tag takes effect.
- Line 3775: `DpsMultiplier` reads this mod with `skillCfg` (4172), which has no hand condition, so a
  tag would silence it. Add it once instead, guarded by `globalOutput.RuthlessDpsModAdded`.

**Sweep (done during the review):** every other `NewMod` inside the three pass loops is already
safe:

- guarded once-only: the `…Calculated` flags at 3600, 3706/3708, 3846/3848 and 3882–3886;
- deliberately per hand: the trauma rate, halved for dual wield, at 2985–2987;
- already hand-tagged: 2843;
- idempotent `FLAG` mods: 4627, 4637, 5415.

**Specs:** dual-wield identical weapons.

- Inevitable: equal `CritMultiplier` on both hands.
- Bifurcate: equal crit bonus on both hands.
- Ruthless: stun buildup ×2, not ×4, and the MAX-mode DPS factor applied once.

### B3: The Thorns re-flag double-counts generic increased Damage (S · medium)

**Where:** [924–929](../src/Modules/CalcOffence.lua#L924) (upstream code) and
[933–938](../src/Modules/CalcOffence.lua#L933) (the fork's Briarpatch copy).

**Problem:** `Tabulate("INC", { flags = ModFlag.Thorns }, "Damage")` also returns every `Damage` INC
mod with flags 0, because `ModList:TabulateInternal` matches `band(flags, mod.flags) == mod.flags`.
Those mods are re-added with the Attack or Spell flag, so generic "increased Damage" counts twice.

**Affected skills:**

- Those with `additive_thorns_damage_modifiers_apply_to_attack_damage`: `TriggeredTrailOfCaltropsPlayer`
  (act_dex), `TriggeredCaltropsPlayer` (sup_dex) and `TriggeredBrambleslamPlayer` (sup_str).
- The fork's `ThornsDamageApplyToSpellDamage` path.

**Fix:** wrap both `NewMod` calls in `if band(mod.flags, ModFlag.Thorns) ~= 0 then`, as the sibling
SpellDamageAppliesToAttacks block at [912](../src/Modules/CalcOffence.lua#L912) already does.
Thorns damage mods carry `flags = ModFlag.Thorns` (`ModParser.lua:772`).

**Spec:** Brambleslam with custom mods "10% increased Damage" and "20% increased Thorns damage". The
summed Damage INC under the attack config should rise by 10 + 20, not 10 + 20 + 10.

### B4: Swift Affliction applies twice to skill durations (S–M · medium)

**Where:**

- `SkillStatMap.lua:955–958` maps
  `support_swift_affliction_skill_effect_and_damaging_ailment_duration_+%_final` to both `Duration`
  MORE and `DamagingAilmentDuration` MORE. Upstream maps it the same way
  (upstream `SkillStatMap.lua:912–915`).
- CalcOffence multiplies both names together at [452](../src/Modules/CalcOffence.lua#L452), 2067,
  2070, 2098, 2106, 2125, 2133, 2152, 2167 and 2968. It does the same at
  [5381](../src/Modules/CalcOffence.lua#L5381) for ailments whose duration is the skill duration.

**Evidence:** Swift Affliction I (−20, `sup_dex.lua:5441`) gives a DurationMod of 0.64 instead of
0.80. Nothing else produces `DamagingAilmentDuration`: there is no ModCache entry, and
`SkillStatMap.lua:957` is the only producer.

**Fix (chosen): keep the mapping and read the stat once per consumer.**

1. At the skill-duration sites (452, 2067, 2070, 2098, 2106, 2125, 2133, 2152, 2167, 2968), drop
   `"DamagingAilmentDuration"` from the name list. `Duration` already carries the stat.
2. At 5381, read `"Duration"` when `<ailment>DurationIsSkillDuration`, and `"DamagingAilmentDuration"`
   otherwise, never both.
3. Leave 2182 (Soul Gain Prevention) alone; it already reads one name or the other.

**Rejected alternative:** deleting `Duration MORE` from the mapping. `CalcTriggers.lua:2009/2042`
read only `"Duration"` and would lose Swift Affliction.

**Specs:**

- A duration skill with Swift Affliction I: DurationMod 0.80.
- A bleed-inflicting attack with Swift Affliction I: BleedDuration ×0.80.
- A skill with `bleedDurationIsSkillDuration`: ×0.80, applied once.

### B5: Crit-only modifiers leak onto every hit through a shared skillCond (S · medium)

**Where:** [5731–5732](../src/Modules/CalcOffence.lua#L5731) (the Bleed/Poison chance loop) and
[6088–6091](../src/Modules/CalcOffence.lua#L6088) (the fork's impale chance loop).

**Problem:**

- `copyTable(cfg, true)` copies only one level (`Common.lua:495–505`), so `critCfg.skillCond` is the
  pass config's own `skillCond` table.
- The loop ends on `"OnCrit"` and leaves `CriticalStrike = true` set for the rest of the ailment
  pass. For spells the pass config is `skillCfg` itself.
- The impale loop then never sets the flag back to false for `OnHit`.
- Crit-only modifiers therefore apply to every hit: stun buildup and duration, shock effect, freeze
  buildup, knockback, and the `OnHit` impale chance.

**Fix:** give the copy its own chained `skillCond`, using the `CalcActiveSkill.lua:763` pattern:

```lua
critCfg.skillCond = setmetatable({ CriticalStrike = (val == "OnCrit") }, { __index = cfg.skillCond })
```

Apply it at both sites; in the impale loop, set `false` explicitly for `OnHit`.

**Sweep (done):** the other `copyTable(…, true)` sites are safe. Line 494 replaces a whole top-level
table, and 6248, 6249, 6296 and 6308 change only scalar fields. Line 887 is fixed by U1.

**Specs:**

- "30% more Stun Buildup with Critical Hits" at 0% crit chance leaves heavy stun buildup unchanged.
- "Critical Hits with Spells inflict Impale" (`ModParser.lua:4384`) on a non-crit spell gives
  `ImpaleChanceOnHit` 0.

### B5b: Ailment magnitude always counts as "inflicted with a Critical Hit" (M · medium)

**Where:** [5350](../src/Modules/CalcOffence.lua#L5350): the ailment `dotCfg` hard-codes
`skillCond = setmetatable({ ["CriticalStrike"] = true }, critMetatable)`. The magnitude is computed
at [5496](../src/Modules/CalcOffence.lua#L5496).

**Problem:** "X% increased Magnitude of Bleeding/Poison/Damaging Ailments you inflict with Critical
Hits" (e.g. ModCache:4334) scales every ailment instance, not just the share that comes from crits.

**Fix:**

1. First run `git log -S'["CriticalStrike"] = true },critMetatable'` to find out why the flag is
   forced. Something else may rely on it.
2. Then compute the magnitude twice: with a non-crit `dotCfg` (same chained-`skillCond` pattern as
   B5, `CriticalStrike = false`) and with the crit one.
3. Weight the two by the ailment crit share (`ailmentCritChance`, about line 5495). Alternatively,
   apply each to its own part in `calcAilmentDamage` (`baseFromCrit`).

**Spec:** "40% increased Magnitude of Bleeding you inflict with Critical Hits" at 5% crit chance:
magnitude ×(1 + 0.4 × crit share), not ×1.4.

### B6: "Final only" repeat mode keeps the wrong share of damage (S · medium for users of the option)

**Where:** [3251–3253](../src/Modules/CalcOffence.lua#L3251).

**Problem:**

- `DPS MORE -100/R` keeps (1 − 1/R) of the damage. "Only the final repeat deals damage" means 1/R.
- With R = 1 the result is MORE −100, i.e. 0 DPS.
- The `repeatMode` value persists in `configInput` while the option is hidden
  (`ConfigOptions.lua:1001`, `ifCond = "alwaysFinalRepeat"`). So after switching the main skill, a
  non-repeating skill can silently show 0 DPS.

**Fix:** `if (output.Repeats or 1) > 1 then NewMod("DPS", "MORE", -100 + 100 / output.Repeats, "Only Final Repeat") end`

**Spec:** with `repeatMode = "FINAL"`, a non-repeating skill keeps its DPS, and a 3-repeat skill gets
×1/3.

### B7: The conversion merge depends on hash order (S · low-medium)

**Where:** [2555–2565](../src/Modules/CalcOffence.lua#L2555),
`for fromType, data in pairs(tempConversions)`.

**Problem:** two entries write to the same key.

- The entry for the unconverted part (`fromType == damageType`) adds its global conversions into
  `conversionTable[D][X]`.
- The entry for the skill-converted part X overwrites that same key with `data.base`.

Whichever entry `pairs()` visits last wins.

**Fix:** use two loops. The first writes every `base` and `mult`; the second adds every `conv` amount.

**Spec:** skill 50% Physical→Lightning, global 20% Physical→Lightning, and global 40%
Lightning→Cold. Expect Physical 40, Lightning 40, Cold 20, whatever the insertion order.

Whether globally converted Lightning should itself be converted further to Cold is a separate
chain-rule question for Phase 6. Record it in the decisions log; don't change it here.

---

## 7. Phase 3: fork model fixes

These items change models the optimizer scores, so the decision gates in §11 come before the code.

### F1: Impale, replace the PoE1 model (L · high · gate G1)

**Where:**

- [6086–6151](../src/Modules/CalcOffence.lua#L6086): chance wiring, stored damage, stack count and
  the explosion.
- [6592–6667](../src/Modules/CalcOffence.lua#L6592): ImpaleDPS and ImpaleExplosionDPS.
- `CalcSections.lua:661–690`: display rows.
- `SkillStatMap.lua:2537–2550, 3706`: impale stats.
- `Data.lua:278` (`ImpaleStoredDamageBase = 0.1`) vs `Misc.lua:101` (`ImpalePercentage = 0.3`).
- `Calcs.lua:152/168`: the Full DPS harvest of ImpaleDPS.

**Problem:**

- **The PoE1 model is switched on.** The 1.0 wiring (commit `0f0e99985`, 2026-12-07) set
  `ImpaleChance` and thereby activated PoB's dormant PoE1 model: 10% stored
  (`data.misc.ImpaleStoredDamageBase`) × every stack (20) added to every hit of the skill that
  inflicts the impale. The Impale probe shows Impale DPS at twice the hit DPS.
- **The repo's PoE2 data says otherwise:**
  - the Impale support: "causing them to Impale on Hit but making them unable to Extract Impale
    themselves" (`sup_dex.lua:2580`; stat `cannot_consume_impale`, unmapped);
  - Bone skill text: "Shrapnel Impales enemies Hit, causing subsequent Attack Hits … to deal extra
    damage" (`act_int.lua:1812`);
  - `extract_up_to_X_additional_impale_stacks_on_hit` (`shadow_1_0.lua:1006`): one stack per
    extracting hit by default;
  - the game constant `ImpalePercentage = 0.3` (`Misc.lua:101`);
  - the stat text "Critical Hits cannot Extract Impale";
  - the fork's own 1.0 note: "Hits that can inflict Impale can never remove it" [NEEDS OFFICIAL
    CONFIRMATION].
- **Stacks:** line 6113 turns an explicit 0 into the maximum. `CalcPerform.lua:4238–4242` already
  defaults the enemy multiplier to the maximum when unset, so this fallback only breaks an explicit 0.
- **Explosion:** the term at [6150](../src/Modules/CalcOffence.lua#L6150) is a ratio
  (`impaleHitDamageMod × share`), not damage. The probe shows 2 "damage" per explosion against about
  148 stored.

**Gate G1** (decide and log as a D-entry before writing code):

- Extraction rule (1.0): a hit that can inflict Impale never extracts. Other Attack Hits extract,
  unless the skill has `cannot_extract_impale`.
- Stored per impale: `ImpalePercentage` × impale magnitude.
- One stack, plus `extract_up_to_X_additional_impale_stacks_on_hit`, per extracting Attack Hit.

Recommendation: adopt it. The official 1.0 data that upstream exported (`d6633d642`, on
`upstream/dev`) supports the rule, not just the mirror note:

- the 1.0 Impale support has no `cannot_extract_impale` stat, yet reads "causing them to Impale on
  Hit, but be unable to extract Impales";
- none of the natively impaling 1.0 skills (Ethereal Knives, Bonestorm, Whirling Blades, Shrapnel
  Trap, Bonespear Field, Vile Disruption, Cluster Trap, Impaling Blade) carry the stat;
- the stat appears only on skills that don't impale (Blade Vortex, Graven Stakes, Maligaro's
  Perfection, the Crystalline Shards support), to stop their hits from extracting.

The fork already took the 20-stack cap from the same 1.0 notes (D-018).

**F1a: stop crediting the skill that inflicts the impale (exact, no approximation).**

1. Map `cannot_extract_impale` (the 1.0 name) and `cannot_consume_impale` (the current data's name)
   to `flag("CannotExtractImpale")` in SkillStatMap. Census: −1 support stat on the current data.
2. In the impale block, export per pass and combine after the loop:
   - `ImpaleStoredPerImpale` = `PhysicalStoredCombinedAvg × data.misc.ImpalePercentage × magnitude`,
     where magnitude is the existing `storedExpectedDamageModifier`;
   - `ImpalesPerSecond` = landed hits per second × impale chance.
3. A skill extracts only if it is an Attack, has no impale chance (the 1.0 rule) and lacks
   `CannotExtractImpale`. For the skill that inflicts the impale: `ImpaleModifier = 1`,
   `ImpaleDPS = 0`, and an info message saying that other skills' Attack Hits extract its impales.
4. Revert 6113 to `m_min(maxStacks, configStacks)`.
5. Stop reading `ImpaleStoredDamageBase` in CalcOffence. CalcDefence's enemy-impales-on-you is L19.
6. In CalcSections, replace the "Damage Mod." rows with "Stored damage per Impale" and "Impales per
   second".

**F1b: pair the extracting skill with the impaling skill (Use approximations; Phase 6 marking).**

Follow the Thorns and Virulent Burst precedent (`calcs.getCachedOutputValue`).

1. For a skill that can extract, find the impaling skill in `actor.activeSkillList`: the highest
   cached `ImpalesPerSecond` (ponytail: first match; a config pick later).
2. Extraction rate = min(the extracting skill's landed Attack Hits per second ×
   (1 + additional extractions) × (1 − crit share when "Critical Hits cannot Extract Impale"),
   the impaling skill's `ImpalesPerSecond`).
3. ImpaleDPS (extracting skill) = extraction rate × the impaling skill's `ImpaleStoredPerImpale` ×
   (1 − impaleResist/100) × impaleTaken. For show-average skills, convert to per use (the D-020 F1
   precedent).
4. Explosion (1.0): `ImpaleExplosionDPS` = extraction rate × `ImpaleStoredPerImpale` ×
   `data.misc.PoisonImpaleAoEDamagePercentage` × the Poisoned share / 100. This replaces the
   unit-broken line 6150.
   - The official 1.0 `Misc.lua` (upstream) sets the explosion at 20%, not the 100% the mirror note
     implied. It also has Spectral (0.6) and Electrified (0.4) variants, the latter with
     `ElectrifiedImpaleAOEMoreElectrocutionBuildup` 800, and a 1.5 m radius (`BaseImpaleAOERadius`
     15).
   - Model the Poison variant now; give the other two a ponytail until their trigger conditions are
     mapped.
5. Full DPS: the impaling skill contributes 0 and the extracting skill contributes the extraction
   DPS, so nothing is counted twice.
6. Ponytail: assumes both skills are used on the same target at their full rates. Upgrade path: a
   rotation model, or shares measured in game.

**Specs:**

- Rewrite `TestImpaleExplosion` (line 30 currently asserts the impaling skill's `ImpaleDPS > 0`).
- New `TestImpale`:
  - the impaling skill's ImpaleDPS is 0;
  - pairing with approximations on, and off;
  - the Impale support's flag;
  - the explosion scales with the impaling skill's physical hit;
  - an explicit stack config of 0 means no stacks.

**Census:** −1 (`cannot_consume_impale`). **Ripple:** impale builds lose most of their Impale DPS
until F1b lands (the probe's +200% of hit DPS goes to 0 for the skill that inflicts the impale).

### F2: Aftershock, reach the per-use score and parse the 1.0 lines (M · high for slam builds · gate G2)

**Where:**

- [4186–4201](../src/Modules/CalcOffence.lua#L4186): `DpsMultiplier × (1 + chance/100)`.
- [6495](../src/Modules/CalcOffence.lua#L6495): show-average `CombinedDPS = AverageDamage`, which
  excludes `DpsMultiplier` ([4707](../src/Modules/CalcOffence.lua#L4707)).
- `ModParser.lua:2355–2358`.
- Unparsed ModCache literals at 1500, 1501, 2248, 2249 and 2815, plus 2246, where two mods are
  concatenated on one line.

**Problem:**

- Rolling Slam, Sunder, Leap Slam and Supercharged Slam are all
  `base_skill_show_average_damage_instead_of_dps`, so Aftershock never reaches their scored number.
  Supercharged Slam's own per-stage hits miss it for the same reason.
- Every 1.0 tree line "N% Surpassing chance for (Mace|Shapeshift) Slam Skills you use yourself to
  cause an Aftershock" is unparsed. So the 1.0 tree feeds no `AftershockChance` at all.
- `output.AftershockChance` is written on the per-hand pass output.

**Fix:**

1. Write `globalOutput.AftershockChance`. The value doesn't depend on the hand; it reads `skillCfg`.
2. **Gate G2 (recommended):** add a per-use hit channel, `HitsPerUse` (a MORE modifier, default 1).
   - It feeds both `DpsMultiplier` (per second, as today) and the show-average score:
     `CombinedDPS = AverageDamage × HitsPerUse`, and the same for CombinedAvg, with a breakdown line.
   - Aftershock multiplies `HitsPerUse` instead of `DpsMultiplier`.
   - Supercharged Slam's "DPS MORE 100 per stage" (`act_str.lua:18913/18996`) moves to `HitsPerUse`
     too. It is a show-average slam with the same gap.
   - **Rejected Option B** (CombinedDPS = AverageDamage × DpsMultiplier): `DpsMultiplier` mixes
     per-use hit counts with per-second rate factors. Examples are `CalcMirages.lua:380`
     (× 1/cooldown), `CalcTriggers.lua:1993` (× rate × hitTime) and Ruthless's "Only Ruthless Blows"
     (× 1/N). Applying those to a per-use figure would be wrong.
3. ModParser: add the 1.0 wordings, following the `SurpassingProjectileChance` precedent
   (`ModParser.lua:5207–5208`).
   - Plain wording: `AftershockChance` BASE with the `SkillType.Slam` tag.
   - Mace: add `ModFlag.Mace`.
   - Shapeshift: add a second tag, `SkillType.Shapeshift`.
   - "Surpassing" means each full 100% is a guaranteed aftershock, which matches the existing
     (1 + chance/100) multiplier.
   - Update the ModCache literals in place, as §2 describes. Do this after U3: the 1.0 export
     changes these literals (upstream's ModCache has 13% variants as well).
4. F2c audit (done during the review). The other `DPS` sources are the Barrage repeats,
   trap/mine repeat count, grenade "activate twice", dual-wield double hits, Unleash seals, hazard
   rearm, Vile Disruption-style per-debuff MORE (`act_int.lua:4920`), Bone multipliers, trigger hit
   counts, Mad Flight, "Only Final Repeat" and Ruthless MAX. Move one into `HitsPerUse` only when a
   show-average skill uses it and it is a hit count, not a rate.

**Specs:**

- Rolling Slam with "Slam Skills you use yourself cause an additional Aftershock": CombinedDPS
  doubles (per use).
- Parser cases for the three 1.0 wordings.

**Census:** non-gem census, 5 lines move from unparsed to parsed (plus the concatenated line, if it
parses).

### F3: D-020's per-use ailment term counts every active stack (M · medium)

**Where:** [6505–6517](../src/Modules/CalcOffence.lua#L6505) adds `output[ailment.."Damage"]`. That
term is defined at [5631](../src/Modules/CalcOffence.lua#L5631) as ailment DPS × duration, and the
DPS already includes `activeAilments` ([5589](../src/Modules/CalcOffence.lua#L5589)).

**Problem:**

- For a show-average skill with stacking ailments, the per-use term is (stacks × per-instance DPS) ×
  duration. But one use applies HitChance × ailment chance × DpsMultiplier instances.
- Viper Strike, the subject of D-020, is overstated by its active stack count (2 when
  dual-wielding).
- `globalOutput[ailment.."Damage"]` is written inside the pass loop, so dual wield keeps only the off
  hand's value.

**Fix:**

1. In the ailment loop, compute per pass:
   `output[ailment.."PerUseDamage"] = DPS × duration × applicationsForUse / ailmentStacks`,
   where `applicationsPerUse = HitChance/100 × ailmentChance × DpsMultiplier`. The `1/ailmentStacks`
   share is the fraction of applications that survive the stack cap: above StackPotential, new
   applications push old ones out, so each use only banks that share of its instances. (An earlier
   draft used `DPS/activeAilments × duration × applicationsPerUse`, which ignores the stack cap and
   overstates the term several-fold once StackPotential > 1 — and lets attack speed *raise* the
   per-use value, which would reward attack speed on show-average skills for the wrong reason.
   Correct invariant, verified by probe: `PerUseDamage = ailment DPS / Speed`, which falls with
   attack speed.)
2. For ailments that don't stack (strongest instance wins), cap the applications at 1.
3. Combine across hands with `combineStat("…PerUseDamage", "DPS")`.
4. Use `PerUseDamage` in the two D-020 lines (6510, 6517). CombinedAvg keeps the old all-stacks
   term — accumulate it (`CombinedAvg + Damage`), don't rebuild it from the mutating CombinedDPS,
   or later ailments in the loop would pick up the per-use term.

**Spec:** dual-wield Viper Strike, 100% poison chance, PoisonStacks max 2, plus a single-wield War
Spear case (StackPotential > 1). Assert `PerUseDamage ≈ ailment DPS / Speed` (stack-cap aware) and
that +150% attack speed lowers the per-use term.

### F4: Seal skills, pace seals per use (M–L · medium · gate G3)

**Where:**

- [1150–1163](../src/Modules/CalcOffence.lua#L1150): seal repeats go into `output.Repeats`.
- [1503–1507](../src/Modules/CalcOffence.lua#L1503): Salvo projectiles.
- [1316–1370](../src/Modules/CalcOffence.lua#L1316): the seal block.
- [6442](../src/Modules/CalcOffence.lua#L6442): cost per second divided by repeats.
- `CalcTriggers.lua:460`: `ProjectileCount` used as a trigger DPS multiplier.

**Problem:** every use counts the maximum number of seals.

| Skill | Seal data | What the calculation does |
|---|---|---|
| Freezing Salvo | one seal per 750 ms, max 10 | always 11 repeats |
| Ice Shot with Salvo | one seal per 1 s, max 6 | always 7 projectiles |
| Tul's Avalanche | seals come from blocks | always 4 echoes |

Knock-on effects:

- mana per second is divided by 11;
- burst damage is ×11;
- the per-repeat area and the final-repeat double-damage chance scale with the inflated count;
- trigger DPS scales with `ProjectileCount`.

Two upstream bugs sit in the same block. `m_max(output.TimeMaxSeals, totalCastSpeed * 1.1)` at
[1350](../src/Modules/CalcOffence.lua#L1350) and 1360 mixes seconds with casts per second. The
AreaSeal branch also lacks the `not skillData.hitTimeOverride` guard that DamageSeal has, so Expand
on Firestorm overwrites Firestorm's own hit time.

**Gate G3:** model seal-broken repeats as extra hits per use. That is the upstream DamageSeal
precedent at [1342–1353](../src/Modules/CalcOffence.lua#L1342) (`DPS MORE` = seals per cast × repeat
damage). Don't model them as `output.Repeats`, which PoB treats as time-consuming executions: cost
÷ R, cooldown cap × R. This reverses the `TestSeals` expectations of Repeats 11, 13 and 5.

**Fix:**

1. **Seals per use.**
   - With the existing `UseMaxUnleash` config ("wait for max seals"): `SealMax`, and
     `hitTimeOverride = m_max(TimeMaxSeals, 1.1 / useRate)`.
   - Otherwise: `min(SealMax, 1 / (useRate × SealCooldown))`.
   - For `useRate`, extend the existing `totalCastSpeed` pre-estimate (line 1318) to attacks, using
     the main-hand `AttackRate` and `SkillAttackTime`.
   - Ponytail: the estimate ignores action speed and flat base-time adders. Upgrade path:
     `env.approxPrev.Speed` in the approximations second pass.
2. **Freezing Salvo family** (`RapidFireRepeatsPerBrokenSeal`, not DamageSeal):
   - add `DPS MORE` = seals × repeats per seal × 100 (× `SealRepeatPenalty` if present);
   - set `AverageBurstHits = 1 + SealMax × repeats per seal`;
   - leave `output.Repeats` alone.
3. **Salvo** (`AdditionalProjectilesPerBrokenSeal`): `ProjectileCount += seals per use × per-seal
   count`.
4. **Tul's Avalanche** (seals from blocks): take seals per use from the on-block event rate (the E1
   on-block increment) if present. Otherwise use 0 with an info message, marked as a ponytail.
5. Fix the unit mix at 1350/1360 to `1.1 / useRate` (the attack-aware rate from step 1, not the
   spell-only `totalCastSpeed`), and add the AreaSeal `hitTimeOverride` guard.

**Specs:** rewrite `TestSeals`:

- Freezing Salvo at a fixed attack rate gives the expected seals per use.
- The `UseMaxUnleash` path gives `SealMax`, with hit time equal to `TimeMaxSeals`.
- Salvo projectiles are paced.
- Mana per second is no longer divided by seal repeats.
- Expand on Firestorm keeps Firestorm's hit time.

**Implementation notes (2026-12-14):**

- The sustained `DPS MORE` formulas in the DamageSeal and AreaSeal branches were unified onto the
  same paced `SealsPerUse` (the old ad-hoc `1/(SealCooldown × totalCastSpeed × 1.1)` estimate
  dropped the SealMax cap and used the spell-only rate; for spells `useRate == totalCastSpeed`, so
  spell behaviour only loses the 1.1 margin).
- `AverageBurstHits` set at skill level was squashed back to 1 by the per-pass overwrite
  (`globalOutput.AverageBurstHits = output.AverageBurstHits or 1` in the pass loop). The pass now
  falls back to the skill-level value, which also restores the DamageSeal burst view that was
  silently dead (Unleash showed burst hits = 1 before).
- The `UseMaxUnleash` `hitTimeOverride` is applied in the RapidFire branch too (step 1's rule is not
  DamageSeal-specific): without it, wait-for-max would score 10 seals per use at full cast speed.
- Firestorm's own hit time comes from its data (`fire_storm_fireball_delay_ms` → `hitTimeOverride`
  = 0.2 s), so the AreaSeal guard keeps 0.2 instead of Expand's 8.4 s seal-up time. Side effect,
  same as the DamageSeal precedent: when a skill has its own hit time, the seal branch's area/damage
  mods are skipped entirely — recorded as a known ceiling.
- Probe evidence (`calc_offence_fix/f4_prefix.log` / `f4_postfix.log`): Freezing Salvo Repeats
  11 → 1, `SealsPerUse` = 1/(1.2 × 0.75) = 1.111, TotalDPS 1.7 → 3.6 (+111% MORE), ManaPS
  11.5 → 126 (no more ÷ 11); FS+2 arrows Repeats 13 → 3 (projectile→repeat conversion kept);
  Salvo projectiles 7 → 1.833; Tul's Repeats 5 → 1 with burst view kept at 5 and 0 paced echoes;
  wait-for-max: `SealsPerUse` 10, `hitTimeOverride` 7.5, TotalDPS 2.1 (time-costed volley).

### F5: Thorns retaliation speed only for the hidden Thorns skill (S · low-medium)

**Where:** [2938](../src/Modules/CalcOffence.lua#L2938),
`elseif skillFlags.thorns and skillModList:Flag(nil, "Condition:UseApproximations")`.

**Problem:** five skills carry `thorns = true`. Only the hidden `ThornsPlayer` (`other.lua:21276`)
retaliates on enemy hits; the branch also catches the other four, which then get a wrong, non-zero
speed with approximations on. Barbs and Quill Burst are both listed as "Not modelled" in
`docs/archive/calculationGapsPlan.md:339–340`.

| Skill | Where | What it actually does |
|---|---|---|
| `TriggeredBarbsPlayer`, `…Two`, `…Three` | `sup_str.lua:581/647/713` | Thorns on the next 4 hits after a retaliation (`deal_thorns_damage_on_hit_for_X_hits_after_thorns_trigger`) |
| `TriggeredQuillburstPlayer` | `sup_str.lua:5736` | 0.15 s cooldown; cannot hit the target it was triggered from |

**Fix:** gate on `activeSkill.activeEffect.grantedEffect.id == "ThornsPlayer"`.

**Spec:** with approximations on, Barbs or Quill Burst as the main skill keep the speed they have
with approximations off.

**Done (2026-12-14):** gate applied as specified. Probe `calc_offence_fix/probes/dbg_f5.lua`
(`f5_prefix.log` / `f5_postfix.log`): TriggeredBarbsPlayer and TriggeredQuillburstPlayer pasted as
main skills with 4 approximated enemy hits/s — speed 2 (= 4 × 0.5, the bug) before, 1 = the
approximations-off speed after. Spec added to `TestAttacks` (parity for both skills). ThornsPlayer
itself is unaffected by construction: its grantedEffect.id matches the gate.

---

## 8. Phase 4: low-severity batch

Each row is a small increment. Those marked "spec" change a value and get a spec. The others are
display-only or latent, and a targeted spec run is enough.

| ID | Where | Problem | Fix | Spec |
|---|---|---|---|---|
| L1 | [2262](../src/Modules/CalcOffence.lua#L2262) | `costs.order` lacks `RagePerMinute`, so Bear Rampage and Wyvern Flame Breath (act_str) have no rage per second. `ESPercent` and `UnreservedManaPercent` are also missing, but no skill uses them. | Add `"RagePerMinute"` | spec |
| L2 | [2312](../src/Modules/CalcOffence.lua#L2312), 2385–2397 | Per-minute costs are rounded to whole units per second: `ManaPerMinute 417` becomes 6 instead of 6.95. | Skip the integer rounding for `PerMinute` resources | spec |
| L3 | [3559](../src/Modules/CalcOffence.lua#L3559), 3582, 3610, 3655, 3701, 3731 | `storedUses or 0 + X` parses as `storedUses or (0 + X)`, so extra warcry cooldown uses are ignored. A missing `storedUses` gives 0 uptime. | `(value.skillData.storedUses or 1) + X` | spec |
| L4 | [4153](../src/Modules/CalcOffence.lua#L4153) | The same precedence bug in `TripleDamageChance`. Latent: nothing produces `SelfTripleDamageChance` or `TripleDamageChanceOnCrit`. | Parenthesise | none |
| L5 | [4205](../src/Modules/CalcOffence.lua#L4205) | Enemy rarity has no "Magic" case, so the fork's "Is the enemy Magic?" option (`ConfigOptions.lua:2232`) uses the Normal culling threshold (35) instead of `CullingStrikeMagicThreshold` 20 (`Misc.lua:107`). | Add the Magic case | spec |
| L6 | [4452](../src/Modules/CalcOffence.lua#L4452) | `resist × (1 − (partial + chance))` adds two independent chances; 60% + 60% turns armour damage reduction into a bonus. | `resist × (1 − partial/100) × (1 − chance/100)` | spec |
| L7 | [2646–2648](../src/Modules/CalcOffence.lua#L2646) | The gem's `attackTime` overrides only the off-hand `AttackRate`. Affects Resonating Shield (`act_str.lua:15845`), Parry and Shield Block (`other.lua:12651/13547`). Low confidence. | First check whether these skills run a main-hand pass; then apply to both hands or document | if changed |
| L8 | [2783–2789](../src/Modules/CalcOffence.lua#L2783), `Data.lua:261` | Offence accuracy falloff ends at 9 m (`AccuracyFalloffEnd = 90`; upstream is the same). `CalcDefence.lua:1521–1522` and the `ConfigOptions.lua:1870` tooltip say 12 m. Both values came in one bulk upstream commit, and the 1.0 data has no constant for it. It only matters when an enemy distance is configured: an unset distance gives 0, because `Sum(…)/10 or 25` never falls back (0 is truthy in Lua). | Gate G4: set `AccuracyFalloffEnd = 120` provisionally (the tooltip states the rule, CalcDefence implements it), tagged for an in-game check (Phase 6) — **done, D-043**: 12 m adopted (two of three sources); distance table `{2, 7, 12}`; regression guard in TestAttacks | spec |
| L9 | (folded into F4) | The `TimeMaxSeals` unit mix and the AreaSeal guard. | See F4 step 5 | in F4 |
| L10 | [2770–2771](../src/Modules/CalcOffence.lua#L2770) | For attacks, `AverageBurstHits` reads `output.Repeats` from the pass table before line 2963 sets it, so burst damage ignores repeats. | Read `globalOutput.Repeats` | spec |
| L11 | `SkillStatMap.lua:3985–3987`, [591](../src/Modules/CalcOffence.lua#L591) | Fork mapping: `firestorm_secondary_radius_+_if_consumed_fire_infusion` maps to `AreaOfEffect BASE`, which grows the primary radius. | Map it to a new `AreaOfEffectSecondary` BASE and add that term to the secondary `baseRadius` | spec |
| L12 | `SkillStatMap.lua:475–477`, [1185–1191](../src/Modules/CalcOffence.lua#L1185) | Fork mapping: Echoing Cry's "{0}% more area of effect per time they have Echoed" (`gem_stat_descriptions.lua:32280`) is applied as INC. | Add a MORE consumer (`AreaOfEffect MORE` = value × (R − 1), halved in average mode) | spec |
| L13 | [5496–5542](../src/Modules/CalcOffence.lua#L5496) (fork) | Bleed aggravation divides crit chance by accuracy even outside effective mode. Jagged Ground's "chance for Bleeding to be Aggravated when inflicted" (`ModParser.lua:2629`) is counted per hit, not per bleed application. | Gate the division on `env.mode_effective` (as Thorns does at about 6808); count the Jagged Ground chance per bleed application — **done, D-042**: new `AggravateBleedOnInflictChance` stat (per infliction); the critShare gate is not spec-observable (MAIN mode forces EFFECTIVE), regression guard only | spec |
| L14 | [4072–4085](../src/Modules/CalcOffence.lua#L4072) (fork) | Nebuloch's forced crits skip the accuracy roll in effective mode, and `breakdown.PreEffectiveCritChance` (copied at 4049) goes stale. | Multiply the forced 100% by `AccuracyHitChance/100`; update the breakdown — **HELD pending a game-rule ruling (D-042)**: the `critOverride == 100` branch (identical upstream) and the existing charge specs treat guaranteed crits as skipping the confirmation roll, so the planned fix would make the Nebuloch approx (share × acc) inconsistent with the exact path (100). Nebuloch was also reworked in PoE2 1.0 and the repo data still carries the pre-1.0 wording | spec |
| L15 | [7020–7027](../src/Modules/CalcOffence.lua#L7020) | When the mirage's Ignite or Bleed is stronger, the skill's own value is zeroed, but the mirage's goes only into `MirageDPS`, never CombinedDPS. With CanStack, the zeroing misses `TotalIgniteDPS`. | Add the mirage value to CombinedDPS; zero the `Total*` field consistently — **done, D-042**: `TotalIgniteDPS`/`TotalBleedDPS` are never assigned anywhere in this codebase, so the TotalDotDPS terms always fall back to the zeroed keys and zeroing them is sufficient; the spec stubs the mirage output (a real Mirage Archer needs Spirit + bow/spear) | spec |
| L16 | [1888–1889](../src/Modules/CalcOffence.lua#L1888), 1884, [427](../src/Modules/CalcOffence.lua#L427) | `output.EffectiveCooldown` is set only inside `if breakdown`, so the Calcs tab and the sidebar/optimizer disagree. Also `cooldown or 0 + added` (1884), and `cooldown and nil or added` always returns `added` (427). | Move the output assignment out of the breakdown block; fix the two expressions — **done, D-042 (upstream port, verbatim upstream 1958–1986)**: headless MAIN mode always builds the breakdown, so the visible fix is not observable headless; the spec is a regression guard on the BASE/AVERAGE mode split | spec |
| L17 | various | Display-only breakdown mismatches: 216 vs 221 (more min/max missing); 1376–1383 (shows a cast-speed factor the value lacks); 1602 (aura INC + magnitude added, value multiplies); 1614 (`and` should be `or`); 2113/2140 (test the primary `output.DurationMod`); 2216 (`reserveDuration` key case, so `ReserveDurationUptime` is never computed); 2839 (hit-chance guard always true); 3392 (min vs max); 4129 (`%d%%` on a fraction); 5223 (copy-paste into `…Max`); 5217–5219 (`EffMult` only in CALCS mode); 6535–6540 (parry breakdown). | Fix each line — **done, D-043**: all 12 fixed (per-item dispositions in D-043); the dead poise `…Min/Max` writes are deleted rather than repaired; the `exceedsHitChance` second conjunct was a dead term (always truthy) and is dropped | none |
| L18 | `docs/calcOffence.md` | The line links are stale. | Point them at the pass setup (2581) and the loops (2760, 3528, 5110), and `calcs.perform`'s output initialisation at `performPass` (about `CalcPerform.lua:2185`) — **done, D-043**: retargeted to current anchors — `CalcPerform.lua#L2190` (performPass output init), `CalcOffence.lua#L2666` (passList), `#L2844`/`#L3626`/`#L5245` (the three pass loops) | none |
| L19 | `CalcDefence.lua:2658` | Enemy impales on you still use PoE1's `ImpaleStoredDamageBase`. Follow-up to F1, outside CalcOffence. | Apply the F1 model to the defence side — **blocked, D-043**: explicit F1 follow-up; no F1 model exists yet (gate G1 + U3) | spec |

Recorded, no action: Fissure DPS and the impale explosion would double-count for dual-wield
"combined hit" skills. No PoE2 skill has that flag yet (`SkillStatMap.lua:452` note), so this is
dormant.

---

## 9. Phase 5: full upstream sync

Run this in its own window after Phase 2, and before F1 and F2 (G5, §3). These commits are too
large or too entangled with fork work to cherry-pick.

| Commit | Why it needs its own window |
|---|---|
| `80a3603fb` PoE2 triggers | Deletes `CalcMirages.lua` (422 lines) and rewrites trigger handling. The fork's `CalcTriggers.lua` has +889 lines of its own. |
| `11b8d21c0` PoE2 leech | The fork's leech is still pre-PoE2. Touches CalcOffence's leech block (4987–5098) and the parser. |
| `efee68360` 1.0 Decay debuff | CalcPerform +136 lines; interacts with B5b/F3 (DoT). |
| `22163e4f8` Selfless Remnants | CalcPerform +113 lines; collides with the fork's Ward-per-Remnant (`ffcafe122`). |
| `d6633d642` 1.0 Export | Game data. Coordinate with the Shadow 1.0 track. |
| `875a23c76`, `b136aaca1`, and about 95 others | Same-name bases, tree report performance, many ModParser and data changes. |

**Approach:**

1. Merge `upstream/dev` into a `sync-upstream-<date>` branch.
2. Resolve the hotspots: CalcTriggers, CalcPerform, CalcOffence (leech, Decay), ModParser and
   ModCache, Data.
3. Run the full verify triple and the optimizer reference sweep.
4. Record every conflict decision in the decisions log.

**Gate G5:** run it after Phase 2 and before F1/F2, outside an optimizer sweep.

- Start with a dry-run merge in a scratch worktree, to size the conflicts before committing to a
  window.
- Decide how upstream's official 1.0 export coexists with the fork's Shadow 1.0 mirror data
  (`shadow_1_0.lua`, the converter). Where they overlap, the official export should win.

---

## 10. Re-baselining the optimizer

Run the reference sweep after Phase 2 and again after Phase 3, and log the shifts in
`docs/buildOptimizerRuns.md`. Expected directions:

| Item | Builds affected | Direction |
|---|---|---|
| B1 | Bow Barrage, multi-bolt crossbow | up, by up to about 2–3× |
| B2 | Dual wield with Inevitable Crits, Bifurcate or Ruthless | off hand up |
| B3 | Brambleslam, Caltrops, Trail of Caltrops, Briarpatch | down |
| B4 | Skills with Swift Affliction (durations) | up (less penalty) |
| B5, B5b | Builds with crit-only stun, shock, freeze, impale or ailment-magnitude mods | down |
| B6 | Users of "Final only" | non-repeating skills back from 0; 3+ repeats down |
| F1a | Impale builds | sharply down (the Impale DPS of the impaling skill goes to 0) |
| F1b | Builds with separate impaling and extracting skills | partly back up (with approximations on) |
| F2 | Show-average slams with Aftershock sources, and 1.0 tree Aftershock nodes | up |
| F3 | Viper Strike, and other show-average skills with stacking ailments | down |
| F4 | Freezing Salvo | Total DPS up (seal repeats add no DPS today), burst view up (it was squashed to 1 by the per-pass overwrite), mana per second up |
| F4 | Salvo, Tul's Avalanche | projectile count and trigger DPS scaled by it down; burst down |

**Status (2026-12-14, after Phase 2 + Phase 3):** the reference sweep was re-run and every Phase-0
winner build re-scored under the new code — see D-039 and `docs/buildOptimizerRuns.md` §
"Post-Phase-3 re-baseline". Confirmed directions: B5/B5b down (VS poison −24%) and F3 down
(VS rares −97%, Rolling Slam −91% on the reference builds; the F3 per-use invariant PerUseDamage ==
ailmentDPS / Speed holds, ratio 1.0000). No calc regression: the Hexblast uniques reference build
still scores bit-identically; its sweep Δ is greedy-search divergence. B1/B2/B3/B4/B6/F4 are not
covered by the reference builds; their direction checks remain open. Per-build rescoring (not sweep
winners) is the attribution tool for future re-baselines.

---

## 11. Decision gates

Each gate gets a D-entry in `docs/phase-decisions.md` before its item is coded. Under the
blanket-analogy directive the agent may decide G2–G4 and log them. G1 and G3 reverse earlier logged
decisions (the 1.0 impale wiring and the `TestSeals` repeat semantics), so they are flagged for the
user's sign-off.

| Gate | Question | Recommendation |
|---|---|---|
| G1 | Impale model: extraction-based, with the 1.0 rule that a hit which can inflict Impale never extracts, `ImpalePercentage` 0.3, and one stack per extracting hit? | Yes, backed by the official 1.0 data (§7 F1). Explosion at 20% per the 1.0 constants. |
| G2 | How does a show-average skill's score count extra hits per use? | A `HitsPerUse` channel shared by Aftershock and Supercharged Slam stages. Reject "× DpsMultiplier": it contains rate factors. |
| G3 | Seal repeats as extra hits per use (the DamageSeal precedent) instead of `output.Repeats`? | Yes. Paced by the seal gain rate; "wait for max seals" stays a config option. |
| G4 | Accuracy falloff end: 9 m or 12 m? | 12 m provisionally (two of three in-repo sources), checked in game in Phase 6 |
| G5 | When to run the full upstream sync? | After Phase 2, before F1/F2, outside an optimizer sweep; dry-run merge first |

---

## 12. Traceability

Review finding numbers follow the order in which the review summary listed them.

| # | Review finding | Origin | Plan item |
|---|---|---|---|
| 1 | Impale overvalued (PoE1 model credited to the impaling skill) | fork | F1a, F1b |
| 2 | Aftershock missing from the per-use score; 1.0 lines unparsed | fork | F2 |
| 3 | D-020 per-use ailment term counts every stack | fork | F3 |
| 4 | Seals assume the maximum on every use | fork | F4 |
| 5 | Impale explosion is a ratio, not damage | fork | F1b step 4 |
| 6 | Thorns retaliation speed catches the triggered Barbs skills and Quill Burst | fork | F5 |
| 7 | Barrage DPS MORE units | upstream | B1 |
| 8 | Per-hand `NewMod` compounding (Inevitable, Bifurcate, Ruthless) | upstream | B2 |
| 9 | Thorns re-flag double-counts generic increased Damage | upstream (+ fork copy) | B3 |
| 10 | Swift Affliction duration double count | upstream | B4 |
| 11 | Crit-only mods leak via the shared `skillCond`; ailment `dotCfg` forced to crit | upstream | B5, B5b |
| 12 | "Final only" repeat-mode formula | upstream | B6 |
| 13 | Conversion merge depends on hash order | upstream | B7 |
| | `More("MORE", …)`, Inevitable 1.0, Armour Break leak, Inspiring Ally leak, Withering Disintegration, accuracy breakdown crash, companion revival | upstream fixes | U1 |
| | Critical Weakness and totem-limit duplicate implementations | fork vs upstream | U2 |
| | Triggers, leech, Decay, Selfless Remnants, 1.0 export | upstream | U3 |
| | Low-severity list | both | L1–L19 |
| | Infernal Cry count, Aftershock weapon flags | false positives | dropped (§1) |

---

## 13. Bugs worth reporting upstream

Upstream is read-only for agents, so these are for the user to report. All of them are present on
`upstream/dev` @ `868135ae4`:

- **B1:** Barrage and crossbow sequential `DPS MORE` units.
- **B2:** per-hand `NewMod` compounding (Inevitable, Bifurcate, Ruthless).
- **B3:** the Thorns re-flag without a `band(mod.flags, ModFlag.Thorns)` guard.
- **B4:** Swift Affliction read twice through `Duration` + `DamagingAilmentDuration`.
- **B5, B5b:** the shared `skillCond` after `copyTable(cfg, true)`, and the ailment `dotCfg` forced to
  `CriticalStrike = true`.
- **B6:** the "Final only" formula.
- **B7:** the conversion merge order.
- **L3:** the `storedUses or 0 + X` precedence.
- **L4:** the `TripleDamageChance` precedence.
- **L6:** armour-ignore chances added together.
- **L8:** accuracy falloff, 9 m vs 12 m.
- **L10:** `AverageBurstHits` never set from Repeats for attacks.
- **L15:** mirage Ignite/Bleed missing from CombinedDPS.
- **L16:** `EffectiveCooldown` set only inside the breakdown block.
- **L17:** the breakdown mismatches.

Each report can reuse the matching spec from this plan as its reproduction.
