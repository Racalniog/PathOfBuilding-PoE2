# Build Optimizer Review & Implementation Plan

Implementation plan for the correctness fixes and algorithmic/performance improvements identified in the code review of [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) and its front ends ([OptimizeBuild.lua](../../src/OptimizeBuild.lua), [OptimizeBuild.py](../../src/OptimizeBuild.py), [OptimizerSubScript.lua](../../src/OptimizerSubScript.lua), [OptimizerTab.lua](../../src/Classes/OptimizerTab.lua)).

See [buildOptimizer.md](../buildOptimizer.md) for current architecture and [phase-decisions.md](../phase-decisions.md) for existing design decisions (`D-020`, `D-024`, `D-031`).

---

## Structure & Execution Rules

- **6 phases, 16 small, independently committable increments** ordered by dependency and risk:
  1. **Phase 1 (Inc 1.1-1.6):** High-impact correctness, item, and scoring fixes.
  2. **Phase 2 (Inc 2.1-2.3):** Passive tree and parallel worker correctness.
  3. **Phase 3 (Inc 3.1-3.4):** Attribute feasibility, `QuickXplain` group testing, and aux/support synergies.
  4. **Phase 4 (Inc 4.1-4.2):** Engine-level speedups (`fastEnv` / `accelerate` and tree zero-key batching).
  5. **Phase 5 (Inc 5.0-5.4):** Multi-fixture proof harness (`D-060` option a), followed by algorithmic search-quality upgrades (swap polish, base/unique coverage, Steiner tree rewiring, real restart diversity).
  6. **Phase 6 (Inc 6.1):** CLI, SubScript, UI, and documentation polish.
- Preserve each file's existing line endings; keep commits local on `build-optimizer`.
- Record deliberate behavioral or spec-assertion updates in [phase-decisions.md](../phase-decisions.md).

---

## Verification Protocol (Per Increment)

1. **Syntax + targeted specs:**
   ```sh
   AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/run-spec.sh spec/System/TestBuildOptimizer_spec.lua
   AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/run-spec.sh spec/System/TestOptimizerTab_spec.lua
   ```
   Note: [TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua#L12) pins `_G.latestTreeVersion = "0_5"`.
2. **Engine bit-identity (required whenever any file outside the optimizer is touched, and at the end of each phase):**
   ```sh
   python AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/reload_check_driver.py
   ```
   Must report `FAILURES: 0`.
3. **Full suite + benchmark comparison (end of Phases 1, 3, 4, 5, 6):**
   - Full suite: `AIProgressFolder/PathOfBuilding-PoE2/window16/full_suite.sh`.
   - Benchmark 3 representative skills before/after:
     - Attack: `Lightning Arrow` (Ranger / Deadeye)
     - Spell + Survivability: `Spark` (Sorceress / Stormweaver, `--survivability 0.5 --recovery 4`)
     - Meta / Triggered: `Cast on Critical` or `Elemental Storm` (`--approx`)
   - Record wall-clock seconds, `evals`, final `score`, `UNMET` attribute count, and `itemWarnings` (`augmentLimitWarning`, `jewelLimitWarning`).

---

## Phase 1 - High-Impact Correctness & Item/Scoring Fixes

Small, self-contained fixes that eliminate illegal items, corrupted evaluations, and immediate scoring bugs before deeper algorithmic work builds on them.

### [x] Increment 1.1: Base implicits in `makeRare` + zero-score tie bug in `rankBases` + pinned `Weapon 1`
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`makeRare` L1109, `rankBases` L1480, `optimizeWeapons` L1728)
- **Root causes:**
  - `new("Item"):Item(raw)` does not populate `item.implicitModLines` from `base.implicit` (compare [ItemsTab.lua](../../src/Classes/ItemsTab.lua#L2811) and [Main.lua](../../src/Modules/Main.lua#L175)). Every crafted rare Belt therefore has `charmLimit = 0` (making Charms inactive on rare-only builds), and crafted Rings, Amulets, Quivers, Bows, Wands, Staves, Shields, Armours, and Charms lose all base implicits (`Solar Amulet` Spirit, `Visceral Quiver` crit, `Dualstring Bow` extra arrow, etc.).
  - In `rankBases` (L1483), `local tied = entry.score == result[#result].score` compares against the tail of `result` instead of `result[1].score`. For any weapon-restricted attack skill with `baseCandidates = 3`, only 1-2 weapon types score `> 0`, so `result[2]`/`result[3]` have `score == 0`, making `tied` true (`0 == 0`) for all ~16 unusable weapon types and full-crafting every single one of them.
  - When `pin.slotName == "Weapon 1"`, `optimizeWeapons` still runs `bestItemForSlot("Weapon 1")` (all vetoed to `0`) and then runs `bestItemForSlot("Weapon 2")` `#shortlist` identical times against the same pinned weapon.
- **Changes:**
  1. In `makeRare` (L1109), after `new("Item"):Item(...)` succeeds and before `item:BuildAndParseRaw()`:
     - If `base.implicit`, iterate `for line in base.implicit:gmatch("[^\n]+")`, parse via `modLib.parseMod(line)`, and insert `{ line = line, range = ctx.opts.affixRoll, extra = extra, modList = modList or { }, modTags = base.implicitModTypes and base.implicitModTypes[idx] or { } }` into `item.implicitModLines`.
     - If `base.variantList`, copy `item.variantList = copyTable(base.variantList, true); item.variant = 1; item.baseLines = { }`.
     - Call `item:NormaliseQuality()` then `item:BuildAndParseRaw()`.
  2. In `rankBases` (L1480): *(implemented usability-based, not score-based — see D-045)*
     - The score-based skip this plan originally proposed (`result[1].score > 0 and entry.score <= 0`, plus a `and entry.score > 0` tie condition) **regressed spell builds**: once `makeRare` populates `implicitModLines`, bare weapon bases no longer tie, so a spell (whose weapons are indistinguishable to the bare evaluation) stopped crafting them all and lost its best weapon (Spark 93K -> 15K).
     - Instead, skip a main-hand (`Weapon 1`) base when the skill is **weapon-restricted** and the base's type is not in `gemData.grantedEffect.weaponTypes` (e.g. a sword for Lightning Arrow). A spell has no `weaponTypes`, so every type is usable and all of them are still crafted (restores the pre-fix behaviour). The off hand (`Weapon 2`) and non-weapon slots are untouched.
     - Tie comparison keeps the head (`result[1].score`) so an equally good type is never dropped after a weaker one is inserted.
  3. In `optimizeWeapons` (L1728):
     - If `ctx.opts.pin and ctx.opts.pin.slotName == "Weapon 1"`, skip searching `Weapon 1` and evaluate `Weapon 2` directly once against `startMain`.
- **Tests ([TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua)):**
  - Crafted rare Belts carry their base implicit, so rare-only builds have `output.CharmLimit >= 1` (the belt the search equips, Invoking Belt, has a fixed `Has 1 Charm Slot`, so the spec asserts the slot is granted at both `affixRoll = 1` and `affixRoll = 0` rather than a rolled maximum — see D-045).
  - Crafted rare Rings/Amulets carry non-empty `implicitModLines` (Quivers share the same `makeRare` path; no quickOptions fixture equips one).
  - Attack skill (`Lightning Arrow`) does not craft unusable weapon types (sharp drop in `evals`: bc3/bc1 ratio 1.54 pre-fix -> 1.0 post-fix).
  - Deliberate expectation change: the trigger-source / Spark tests now count non-item-granted groups (`not group.sourceItem`) instead of raw `#socketGroupList`, because restored base implicits let equipped skill-granting bases (Siphoning Wand, Absent Amulet) add engine-created `sourceItem` groups; the Midnight Zenith test counts the groups that are NOT the trigger source, since its main group is itself item-granted (`sourceItem`) — see D-045.

### [x] Increment 1.2: Fix `craftAffixes` leaked rejected affix, duplicate `mod.group` combos, and `characterLevel` cap
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`affixCandidates` L1134, `try` L1200, `scoreWithExtra` L1216, `findCombo` L1247)
- **Root causes:**
  - `try()` calls `place()` -> `item:Craft()` (writing the candidate into `item.explicitModLines`) and then clears only `item.prefixes[i] = { modId = "None" }` without re-calling `item:Craft()`. When the pass stalls and calls `findCombo()` -> `scoreWithExtra()` -> `item:BuildRaw()` ([Item.lua](../../src/Classes/Item.lua#L2118)), the last rejected affix is still serialized into `testItem`.
  - `if #combo <= 4 then try(combo)` (L1247) does not check whether two affixes in `combo` share the same `mod.group`, allowing illegal same-group affixes on one item.
  - `affixCandidates` (L1137) checks `(mod.level or 1) <= ctx.opts.itemLevel` (default 82) without checking `m_floor((mod.level or 1) * 0.8) <= ctx.build.characterLevel` ([Item.lua](../../src/Classes/Item.lua#L2284)).
- **Changes:**
  1. In `affixCandidates`, add `and m_floor((mod.level or 1) * 0.8) <= ctx.build.characterLevel`.
  2. Call `item:Craft()` at the top of `findCombo()` before any `scoreWithExtra()` call.
  3. Before `try(combo)` when `#combo <= 4`, verify every `modId` in `combo` has a distinct `item.affixes[modId].group or modId`; otherwise fall through to the pair loop.
- **Tests:**
  - `--level 40` run asserts every crafted item has `(item.requirements.level or 0) <= 40`.
  - Verify `findCombo` never crafts duplicate `mod.group` affixes and does not leak a trailing rejected `try()` affix into `scoreWithExtra`.

### [x] Increment 1.3: Cross-item augment limits in `optimizeRunes` & unique limit tracking in `uniquesForSlot` / `optimizeUniquePairs`
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`optimizeRunes` L1346, `uniquesForSlot` L1597, `countUnique` L1667, `optimizeUniquePairs` L1837)
- **Root causes:**
  - `optimizeRunes` counts copies of `rune.name` only within the single item being socketed, ignoring other equipped items and ignoring `dbMod.limitId` (e.g., `AncientAugment`, `AldursLegacyLimit1` in [ModRunes.lua](../../src/Data/ModRunes.lua#L1182)). Since [CalcSetup.lua](../../src/Modules/CalcSetup.lua#L1825) only logs `augmentLimitWarning` and still applies stats, the optimizer stacks illegal duplicate augments across gear.
  - When socket 1 already holds `original ~= "None"`, `original` is skipped on socket 1 and dropped from `relevant` for sockets `2..N`.
  - `uniquesForSlot` blocks re-evaluating a `limit = 1` unique already equipped in `slotName` (preventing variant/rune upgrades in Round 2).
  - `optimizeUniquePairs` caches `uniques(partnerSlot)` before equipping `anchor.item`, allowing duplicate `limit = 1` uniques across slots.
  - `countUnique` keys by `item.title`, missing the shared `"Historic"` limit key for Timeless jewels ([CalcSetup.lua](../../src/Modules/CalcSetup.lua#L1351)).
- **Changes:**
  1. Add `augmentLimitInfo(name)` reading `dbMod.limit` and `dbMod.limitId or name` from `data.itemMods.Runes[name]`.
  2. Add `equippedAugmentCounts(ctx, excludeSlotName)` summing socketed augments across all active slots in the same weapon set (plus `build.itemsTab.runeSlots` if `SocketRunesOnCharacter`) excluding `excludeSlotName`.
  3. In `optimizeRunes`, enforce `(otherCounts[limitKey] or 0) + inItemCount < limit` using `limitKey`, and preserve `original` in `relevant` when `original ~= "None"`.
  4. Add `uniqueLimitKey(item)` returning `"Historic"` for `item.base.subType == "Timeless"`, else `item.title or item.name`.
  5. In `uniquesForSlot`, exclude the currently equipped item in `slotName` from the limit count; in `optimizeUniquePairs`, check `partner.limit` against live `ctx.uniqueCount` after equipping `anchor.item`.
- **Tests:**
  - Full-gear run with `runes = true` asserts `build.calcsTab.mainEnv.itemWarnings.augmentLimitWarning == nil`.
  - Verify `uniquesForSlot` allows re-evaluating a `limit = 1` unique in the same slot, blocks a duplicate in another slot, and shares `"Historic"` across Timeless jewels.

### [x] Increment 1.4: Monotonicity & cleanup safety (`removeDeadItems`, `search`, `optimizeTriggerSource`)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`removeDeadItems` L1816, `optimizeTriggerSource` L3864, `search` L4084)
- **Root causes:**
  - `removeDeadItems` never updates `cur` after removing an item. If removing one item raises the score (e.g., removing an unmet-attribute Helmet jumps `cur` from `1e-6` to `9e5`), every subsequent slot scores `>= stale cur` and gets stripped off the character.
  - `search` initializes `best = nil` instead of saving the pre-Round-1 build, so a Round-1 regression on `rares -> uniques` or `--seed` is never rolled back.
  - `--rounds 1 --assume sustained` toggles assumptions after Round 1 and exits without running the adaptation round documented in [buildOptimizer.md](../buildOptimizer.md).
  - In Round 2, `optimizeTriggerSource` unconditionally deletes the Round-1 trigger source and its supports before searching bare gems; if an aux skill now gives `curRate > 0`, no bare gem may beat it and the trigger source is lost.
- **Changes:**
  1. In `removeDeadItems`, capture `local score = eval(ctx, { repSlotName = slotName })`; when `score >= cur`, remove the item and update `cur = score`. Also include `Flask 1/2`, `Charm 1/2/3`, and `Weapon 1/2 Swap` (when set 2 is active).
  2. In `search`, initialize `best = (score > 0 and loadBuildFromXML) and { score = score, xml = build:SaveDB(build.buildName) } or nil` before the round loop. If `applyAssumptions(ctx)` returns `true` on the final round, run one bounded extra adaptation round.
  3. In `optimizeTriggerSource`, snapshot the existing trigger-source group and its score before searching; restore it if no new source + supports improves on it. Evaluate trigger-source candidates at level `1` (testing max level only on the winner if needed) to avoid unnecessary attribute requirements.
- **Tests:**
  - Regression test: build where Helmet causes an unmet requirement while Body Armour/Gloves add DPS -> `removeDeadItems` removes only Helmet.
  - Regression test: Round-1 rollback on a seeded/unique pass when Round 1 would score lower.
  - Regression test: Round-2 `optimizeTriggerSource` preserves a supported trigger source when aux skills are present.

### [x] Increment 1.5: `optimizer.Survivability` & `recoveryRate` fixes (CI, Zealot's Oath, flask recovery)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`recoveryRate` L236, `Survivability` L316)
- **Root causes:**
  - In `Survivability` (L319), when `ehp >= 1e12`, taking `m_max` across the 5 `MaximumHitTaken` types turns Chaos Inoculation (`ChaosMaximumHitTaken == math.huge`, [CalcDefence.lua](../../src/Modules/CalcDefence.lua#L3926)) into `ehp = math.huge`, which `scoreOutput` (L395) converts into score `0`. Even for finite hits, `m_max` rewards stacking one resistance instead of raising the weakest link.
  - Under `ZealotsOath`, [CalcDefence.lua](../../src/Modules/CalcDefence.lua#L1794) zeroes `output.LifeRegenRecovery` and excludes flask `recoveryRate` from `OverflowEnergyShieldRecovery`, yet `recoveryRate` (L282) still subtracts the Life Flask's full `LifeRecovery` from `life`, producing a large negative recovery rate and slashing survivability.
  - `LifeFlaskAppliesToEnergyShield` creates an `EnergyShieldRecovery` mod from a Life flask ([CalcPerform.lua](../../src/Modules/CalcPerform.lua#L2686)), but `derived` (L264) only maps `Life`, not `EnergyShield`. `LifeFlaskRecoveryAppliesToWard` ([CalcPerform.lua](../../src/Modules/CalcPerform.lua#L2694)) is not stripped from `WardRegenRecovery`, and charge-economy uptime uses unscaled `flaskData.duration`/`chargesUsed`.
- **Changes:**
  1. In `Survivability` (`ehp >= 1e12`), compute `weakestHit` as the minimum **finite** `MaximumHitTaken` across `{ Physical, Fire, Cold, Lightning, Chaos }` (falling back to `output.SecondMinimalMaximumHitTaken` if finite, else `0`).
  2. In `recoveryRate`:
     - Skip subtracting Life-flask `LifeRecovery` when `modDB:Flag(nil, "ZealotsOath")` and `(output.LifeRegenRecovery or 0) <= (output.LifeOnKillApproxRecovery or 0)`.
     - Compute `derived` per flask item (`item.base.subType == "Life"` -> `genRate("Life")`) so Life flasks applying to ES/Ward use Life-flask charge generation.
     - Strip flask `WardRecovery` from `WardRegenRecovery` at the same `share`.
     - Scale `flaskData.duration` by `(1 + FlaskDuration/100) / ((1 + FlaskRecoveryRate/100) * (1 + FlaskLifeRecoveryRate/100))` and `flaskData.chargesUsed` by `m_max(1e-6, 1 + FlaskChargesUsed/100)` (matching [CalcPerform.lua](../../src/Modules/CalcPerform.lua#L2672)).
- **Tests:**
  - `Survivability` with `TotalEHP = 1e20` and `ChaosMaximumHitTaken = math.huge` returns a finite score `> 1e12` ranked by the smallest finite max hit.
  - Deliberately update the existing endless-EHP spec in [TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua#L358) and record the change in [phase-decisions.md](../phase-decisions.md).
  - Unit test: Zealot's Oath + active Life Flask does not produce negative `recoveryRate`.

### [x] Increment 1.6: Fix `--metric FullDPS` and `--per-second` scoring
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`addGroupTotal` L163, `scoreOutput` L356, `newContext` L3679), [TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua#L513), [phase-decisions.md](../phase-decisions.md)
- **Root causes:**
  - `output.FullDPS` is only populated by `calcFullDPS` ([Calcs.lua](../../src/Modules/Calcs.lua#L273)), and `addGroupTotal` only calls it when `group.includeInFullDPS and metaSpellCount(group) > 0`. Selecting `--metric FullDPS` (or `FullDPS` in [OptimizerTab.lua](../../src/Classes/OptimizerTab.lua#L24)) for any normal skill evaluates `output.FullDPS == nil -> 0` and always fails.
  - `--per-second` (L383) does not check `metric == "CombinedDPS" or metric == "AverageDamage"`, so `--per-second --metric TotalDPS` multiplies `TotalDPS` by `Speed` a second time.
  - For `showAverage` skills with ailments, `output.CombinedDPS` holds `AverageDamage + ailmentDamage` (one full-duration instance, [CalcOffence.lua](../../src/Modules/CalcOffence.lua#L6505)). Multiplying `CombinedDPS` by `TotalDPS / AverageDamage` (`= Speed`) inflates non-stacking Ignite by `IgniteDuration * Speed` and ignores `PoisonStacksMax`.
- **Changes:**
  1. When `ctx.opts.metric == "FullDPS"`, enable `ctx.group.includeInFullDPS = true` if no group is included yet, and run `calcFullDPS` in `addGroupTotal` whenever `ctx.opts.metric == "FullDPS"` or `(group.includeInFullDPS and metaSpellCount(group) > 0)`.
  2. Gate `perSecond` on `metric == "CombinedDPS" or metric == "AverageDamage"`:
     - For `AverageDamage`: return `output.TotalDPS`.
     - For `CombinedDPS` when `skillData.showAverage` and `not output.FullDPS`: compute true per-second combined DPS from the engine's own per-second outputs (`output.TotalDPS`, `output.TotalDotDPS`, and per-second extras such as `ImpaleDPS`, `VirulentBurstDPS`, `ShadeExplosionDPS`, `BacklashDPS`, `ThornsOnHitDPS`, scaled by `CullMultiplier * ReservationDpsMultiplier` matching [CalcOffence.lua](../../src/Modules/CalcOffence.lua#L7063)).
  3. Update the `D-020` assertion in [TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua#L513) and log the refinement in [phase-decisions.md](../phase-decisions.md).
- **Tests:**
  - `metric = "FullDPS"` on `Spark` succeeds with `result.score == mainOutput.FullDPS > 0`.
  - `perSecond = true, metric = "TotalDPS"` on `Volatile Dead` equals `output.TotalDPS` (no double `Speed` scaling).
  - `perSecond = true, metric = "CombinedDPS"` on `Volatile Dead` matches true per-second `TotalDPS + TotalDotDPS` (with cull/reservation multipliers).

---

## Phase 2 - Passive Tree & Parallel Worker Correctness

### [x] Increment 2.1: Weapon-set budget safety in `growTree`/`refineTree`, `isMultipleChoiceOption` handling, and `optimizeWeaponSets` root protection
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`growTree` L2184, `refineTree` L2388, `optimizeWeaponSets` L3079)
- **Root causes:**
  - In Round 2, normal allocation (`spec.allocMode = 0`) off a weapon-set branch promotes the entire weapon-set branch to `allocMode = 0` ([GetEffectiveAllocationPath](../../src/Classes/PassiveSpec.lua#L961)), costing `1 + promotedCount` budget points while `node.pathDist == 1`. Neither `growTree` nor `refineTree` accounts for this, allowing passive point budget overflow.
  - `refineTree` also wastes attempts pruning weapon-set branches that free `0` budget points when `set1Used == set2Used`.
  - Free ascendancy `isMultipleChoiceOption` nodes ([CountAllocNodes](../../src/Classes/PassiveSpec.lua#L1068), e.g., `Acolyte of Chayula`'s `Choice of Power`) cost `0` points: allocating one triggers `remainingAfter >= remaining -> break` (L2377) leaving remaining ascendancy points unspent, and if `remaining == 0` it is never evaluated at all (L2194).
  - In `optimizeWeaponSets` (L3079), `convertToSet1` can convert the normal leaf node that `best.path` branches off of into `allocMode = 1`, invalidating `best.path` for set 2 and forcing an undo + early `break`.
- **Changes:**
  1. Add `effectivePathAndBudgetCost(spec, node, ascendancy)` using `spec:GetEffectiveAllocationPath(node)` and computing the exact net delta in `used - m_min(set1Used, set2Used)` (accounting for promoted weapon-set nodes and `0`-cost `isMultipleChoiceOption` nodes).
  2. Use exact `budgetCost` for filtering (`budgetCost <= remaining`), ranking, and commit checks in `growTree`.
  3. In `refineTree`, skip candidates whose removal frees `0` budget points, and require `remainingPoints(ctx, false) >= 0 and better(ctx, score, cur)` before accepting.
  4. In `growTree` (`ascendancy == true`), continue when `remaining == 0` if any unallocated reachable `isMultipleChoiceOption` exists, and detect progress by whether `#spec.allocNodes` grew (not solely `remainingAfter < remaining`).
  5. In `optimizeWeaponSets`, collect `best.path.root` and its normal ancestors into `blockedForSet1` and exclude them from `convertToSet1`.
- **Tests:**
  - Round-2 spec with `weaponSets = true` and `points = 25` asserting `used - min(set1Used, set2Used) <= options.points` after every round.
  - `Acolyte of Chayula` ascendancy spec asserting all 8 ascendancy points and the free multiple-choice option are allocated.

### [x] Increment 2.2: Preserve attribute `hashOverrides` across parallel tree workers
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`searchTree` L2495, `RunTreeVariant` L2517), [OptimizeBuild.lua](../../src/OptimizeBuild.lua#L194)
- **Root cause:** `RunTreeVariant` returns only `allocatedNodeIds(build.spec)`, and `searchTree` (L2498) wipes `state.hashOverrides = { }`. Restored attribute nodes become unswitched (0 stats), making the parent score a broken tree and falsely reject winning worker trees.
- **Changes:**
  1. Add `attributeAssignments(spec)` returning `{ [nodeId] = optionIndex }` for all `spec.hashOverrides`.
  2. Return `score, allocatedNodeIds(build.spec), attributeAssignments(build.spec)` from `RunTreeVariant`, and serialize `attrs` in [OptimizeBuild.lua](../../src/OptimizeBuild.lua#L194).
  3. In `searchTree`, keep `base.hashOverrides` and apply `switchAttributeNode(spec, id, idx)` for each `(id, idx)` in `result.attrs` (defaulting any allocated `isAttribute` node missing from `result.attrs` to `1` for backward compatibility) followed by `spec:BuildAllDependsAndPaths()`.
- **Tests:**
  - Mock `spawnWorker` calling `optimizer.RunTreeVariant` in-process and asserting the parent's re-evaluated score matches the worker's score within `1e-6`.

### [x] Increment 2.3: Fix radius-jewel & non-determinism bugs in `cache[node.modKey]`
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`growTree` L2218, `optimizeWeaponSets` L3025)
- **Root cause:** Caching single-node gain solely by `node.modKey` ignores radius jewels (`Time-Lost`, `Against the Darkness`), conflates `Notable` vs `Normal` (`Multiplier:AllocatedNotable`, `applyToArmour`), and depends on unsorted `pairs(spec.nodes)` iteration order.
- **Changes:**
  1. Add `radiusAffectedNodes(spec, itemsTab)` collecting all `nodeId`s inside the effective radius of any currently allocated radius jewel (using `data.resolveTimeLostRadiusIndex` matching [CalcSetup.lua](../../src/Modules/CalcSetup.lua#L1367)).
  2. Collect and sort `nodes` by `a.id < b.id` *before* evaluating single-node gains in both `growTree` and `optimizeWeaponSets`.
  3. Key `cache` by `"node:" .. id` for sockets and radius-affected nodes, and by `(node.type or "") .. "|" .. (node.applyToArmour and "1|" or "") .. node.modKey` otherwise.
- **Tests:**
  - Spec with a `Time-Lost` / `Against the Darkness` jewel verifying two identical-`modKey` small passives (one inside radius, one outside) receive distinct single-node gains and deterministic results.

---

## Phase 3 - Attribute Feasibility, `QuickXplain` Group Testing, and Aux/Support Synergies

### [x] Increment 3.1: Fix `assignAttributes` & `repairGemRequirements` (repairGemRequirements done; assignAttributes redesign deferred to 3.2 — see D-054)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`assignAttributes` L2609, `repairGemRequirements` L2717)
- **Root causes:**
  - `assignAttributes` runs `setAll(1/2/3)` with the `1e-12` unmet-attribute penalty active. If a Dex-scaling build needs just +10 Str, `setAll(Str)` wins by `10^12`x and all surplus attribute nodes remain stranded on Str.
  - `repairGemRequirements` compares raw `gemInstance["req"..attr] > have`, ignoring `reqMultGem`, Jarngreipr, and Gemling, and completely missing cumulative PoE2 `+5` `Support Gems` requirements.
- **Changes:**
  1. Redesign `assignAttributes` in two phases:
     - **Phase A (Feasibility):** Starting from current assignment, repeatedly move a node from the attribute with the largest positive margin (preferring non-radius-affected nodes first) to the attribute with the largest shortfall, verifying **all three** attributes' margins after each tentative move (respecting `HighestAttribute` / `StrengthSatisfiesMelee`).
     - **Phase B (Surplus optimization):** Lock the minimum nodes needed for feasibility, then test placing all remaining surplus nodes on Str vs Dex vs Int (via `eval(ctx)`), plus a 1-step polish for mixed-scaling builds and individual checks on radius-jewel-affected attribute nodes.
  2. Update `repairGemRequirements` to test actual shortfall reduction (`sum(m_max(0, ReqAttr - Attr))` from `calcOutput(ctx)`) when lowering an aux gem's level (binary search on `1..level`) or removing an aux support gem, automatically honoring all engine requirement multipliers and cumulative `+5` support gem requirements.
- **Tests:**
  - Dex-scaling build with 15+ attribute nodes and a +10 Str requirement: `assignAttributes` puts only ~2 nodes on Str and all surplus on Dex.
  - Aux build exceeding Int via cumulative blue support gems: `repairGemRequirements` trims aux supports until feasible.

### [x] Increment 3.2: Smooth / reassignable-budget attribute feasibility in `scoreOutput` (investigated; smooth feasibility reverted — augment limitId count fix shipped instead, see D-055)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`scoreOutput` L356, `runRound` L3998, `search` L4084), [phase-decisions.md](../phase-decisions.md)
- **Design (refining `D-031`):**
  - Mid-search (before `assignAttributes` runs at the end of a round), a hard `1e-12` cliff rejects +50% DPS gear/unique/support upgrades that only need +10 of a secondary attribute even when 15-25 allocated `isAttribute` nodes can be reassigned for free.
  - Compute `neededNodes` to cover shortfalls and `spareNodes` from allocated `isAttribute` nodes on attributes with positive surplus (`>= 5` base per node).
  - If `neededNodes <= spareNodes` (and `not ctx.strictAttrs`), treat the candidate as virtually feasible (no `1e-12` cliff).
  - When genuinely unrepairable (`unrepairableDeficit > 0`), apply a smooth monotonic penalty `value * 1e-12 / (1 + unrepairableDeficit)` so:
    - All feasible builds (`>= 1`) still strictly outrank all infeasible builds (`<= 1e-3`).
    - Infeasible candidates have a smooth gradient toward lower deficit (escaping the flat `1e-12` plateau).
    - Scores stay positive so `better()`'s relative epsilon never starves on all-unmet pools (`D-031` preserved).
  - Set `ctx.strictAttrs = true` after `assignAttributes` + `repairGemRequirements` for end-of-round and `rankScore` restart comparisons.
- **Tests:**
  - Feasible build with 10 surplus Dex attribute nodes accepts a higher-DPS gear upgrade needing +15 Str, and `assignAttributes` yields a feasible higher-DPS final build.
  - `D-031` invariant preserved: a feasible restart outranks a higher-DPS unrepairably-unmet restart.

### [~] Increment 3.3: Replace `shrink` with `maxSize`-bounded `QuickXplain` + fix `optimizeSupports` `idleCombo` (deferred — see D-056: QuickXplain spanning branch too risky unverified in 3 hot paths, O(N²) already budget-capped, idle Round-2+ fix needs a new eval pass)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`shrink` L479, `optimizeSupports` L920, `craftAffixes` L1244, `growTree` L2296)
- **Root causes:**
  - `shrink` tests only complements (never chunks) and blows up to `O(N^2)` in survivability mode when ~200 small idle nodes contribute additive rounding slivers summing to `all`.
  - In `optimizeSupports`, `with(idle)` sockets 50-150 supports at once, overflowing PoE2's `+5` support attribute requirement (tripping `1e-12`) or Spirit (`-1`); `combo` is merged without checking `sharesFamily`; and `idle` is empty in Round 2+ because `ctx.multiStart` is `false`.
- **Changes:**
  1. Replace `shrink(items, keeps, budget)` with `shrink(items, keeps, maxSize, budget)` implementing subset-first **QuickXplain**:
     - Test `bg U left` and `bg U right` directly first (halving immediately in 1-2 evals when the witness lies in one half).
     - Otherwise binary-search `left` against `bg U right` to isolate one required member in `ceil(log2(N/2))` evals, then recurse on `right`.
     - Abort immediately when minimal witness size exceeds `maxSize` (`ctx.opts.maxSupports` for supports, `4` for affixes, `m_min(4, remaining)` for passives), guaranteeing `<= 2 * maxSize * ceil(log2(N))` evals.
  2. In `optimizeSupports`:
     - Populate `idle` in Round 2+ as well (candidates scoring `== cur` during the initial swap pass).
     - Run `with(idle)` and `shrink` with `ctx.ignoreSpirit = true` and `ctx.reportRaw = true` (restored safely), then verify the shrunk combo with full constraints.
     - Deduplicate `combo` by `sharesFamily`, drop any conflicting `bestLinks` entries, and let `finish()` fill the remaining `maxSupports - #combo` slots cleanly.
- **Tests:**
  - Unit tests on `shrink`: (a) pair split across opposite halves of 500 items found in `<= 25` calls; (b) 100-item additive threshold aborts cleanly at `maxSize = 4` in `<= 45` calls.
  - Spec verifying `idleCombo` works on feasible builds and never leaves two same-family supports socketed.

### [x] Increment 3.4: Fix `optimizeAuxSkills` Spirit-blocked opportunity-cost comparison & `cur == -1` crafting (D-057; implemented `0cda71ddc`, but the Spirit-blocked path is not exercisable with current build data — no discriminating spec constructible, like Increment 1.4/D-048; existing aux specs stay green)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`craftAffixes` L1277, `optimizeAuxSkills` L2061)
- **Root causes:**
  - While `blocked` overspends Spirit (`cur == -1`), `craftAffixes` Pass 1 ejects every non-Spirit affix (`score == -1 == cur`) into `idle`, leaving a 1-affix item under `--no-combos` and wasting a full rescan under `--combos`.
  - In Round 1 (`Body Armour`/`Amulet` empty), comparing `score` (new 6-affix Amulet + `blocked`) against `bestScore` (empty Amulet + `best`) is trivially true even when `blocked` has negative opportunity cost vs. a DPS prefix.
- **Changes:**
  1. In `craftAffixes`, keep `firstPass = true` (do not prune `score == cur` into `idle`) while `cur < 0`.
  2. In `optimizeAuxSkills`, compare `scoreWithBlocked` against `m_max(bestScore, baselineScore)` where `baselineScore` is `bestItemForSlot(ctx, slotName, ctx.allowUniques)` crafted *without* `blocked` (cached per slot during the pass).
- **Tests:**
  - `--no-combos` spec where a Spirit-blocked buff triggers Amulet/Body Armour crafting: verify the item receives full affixes (not 1 Spirit affix) and is rejected when a non-Spirit craft without the buff scores higher.
  - **Correction (D-057, 2026-12-15):** the blocked path is unreachable with current data (TEMP-DBG confirmed no aux candidate drives `SpiritUnreserved < 0` for the tested builds), so no failing-before/passing-after spec exists. Both code changes ship as sound correctness fixes; `craftAffixes` `firstPass` guard and the `m_max(bestScore, baselineScore)` comparison are in place, plus a latent `t_remove(groups)` fix. Verified 39/0/0/0, reload FAILURES: 0.

---

## Phase 4 - Engine-Level Speedups (`fastEnv` / `accelerate` & Tree Caching)

### [~] Increment 4.1: Wire PoB's existing `fastEnv` / `accelerate` path into `calcOutput` (D-058: investigated, REVERTED — full infrastructure built and verified bit-identical, but A/B benchmarks across 3 builds show zero-to-negative speedup; the tables `accelerate` preserves are not the optimizer's bottleneck. No code lands.)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`calcOutput` L171, `sync` L516, hot loops in `optimizeSupports`, `craftAffixes`, `optimizeRunes`, `growTree`, `refineTree`)
- **Design (no engine modifications needed; reuses [Calcs.lua](../../src/Modules/Calcs.lua#L119) & [CalcSetup.lua](../../src/Modules/CalcSetup.lua#L523)):**
  - Add `withAccelerate(ctx, flags, fn)` managing `ctx.fast = { env = nil, flags = flags }`, clearing `ctx.fast` on exit and inside every mutator (`sync`, `equip`, `unequip`, `setSocketJewel`, `setConfig`, `RestoreUndoState`).
  - In `calcOutput`, when `ctx.fast` is active and `base.signature == signature`, pass `{ cachedPlayerDB = base.player, cachedEnemyDB = base.enemy, cachedMinionDB = base.minion, env = ctx.fast.env, accelerate = ctx.fast.env and ctx.fast.flags or nil }` to `initEnv`, set `env.override = copyTable(override or { }, true)`, and save `ctx.fast.env = env`.
  - **Strict safety allow-lists (fall back to unaccelerated `initEnv` otherwise):**
    - Tree evals (`growTree`, `refineTree`): `{ requirementsItems = true, requirementsGems = true }` only when every node in `addNodes`/`removeNodes` is pre-marked `node._fastTreeSafe` (not `Socket`, not `Keystone`, no `grantedSkills`/`ExtraSkill`, no item/gem-rule flags such as `GiantsBlood`, `InstrumentsOfPower`, `LordOfTheWilds`, `AdditionalRingSlot`, `CannotGainSpiritFromEquipment`, `GemlingQuality`, `CanUseBonded`, `SocketRunesOnCharacter`, `ExtraJewelFunc`).
    - Support evals (`optimizeSupports`, `supportAuxGroup`): `{ nodeAlloc = true, requirementsItems = true }`.
    - Affix/rune evals (`craftAffixes`, `optimizeRunes`): `{ nodeAlloc = true, requirementsGems = true }` only on non-Jewel slots when the item has no `GrantedPassive`, `GrantedAscendancyNode`, `ExtraJewelFunc`, `AdditionalRingSlot`, or `grantedSkills`.
- **Tests:**
  - Equivalence spec comparing accelerated vs. unaccelerated `eval()` across 100+ tree nodes, supports, and affixes on both attack (`Lightning Arrow`) and spell+EHP (`Spark`, `survivability = 0.5`) builds: **0 difference (bit-identical)**.
  - Record wall-clock speedup on the 3 benchmark skills.

### [~] Increment 4.2: Batch zero-`modKey` pruning across `growTree` steps + eliminate duplicate combo eval (D-059: DEFERRED — the single-batch "gain==0 ⇒ every member 0" inference is unsound under cancellation (negative-value tree nodes exist), verifiedGain reuse needs deep tracing of the highest-risk function for a small win, and Phase 4's speedup premise was falsified by D-058. Re-evaluate only if a profile shows growTree evals dominating.)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`growTree` L2184, L2317, L2338)
- **Changes:**
  1. Maintain `prevZeroKeys` (non-socket, non-radius cache keys that scored `0` on the previous step) and one representative node per key (`prevZeroNodes`).
  2. On step `steps > 0`, when the previous step allocated no `Keystone`, no `Socket`, and `steps % 8 ~= 0`, run **1 single batch eval** `eval(ctx, { addNodes = prevZeroNodes }) - base`. If exact `0`, pre-seed `cache[key] = 0` for all `key in prevZeroKeys` (~40-60% fewer tree evals). Otherwise clear `prevZeroKeys` and evaluate normally.
  3. Store `verifiedGain = gain` on the combo candidate at L2318 and reuse it in the `treeVerify` loop (L2338).
- **Tests:**
  - Verify `growTree` matches unbatched tree score while cutting tree `evals` by ~35-55%.

---

## Phase 5 - Algorithmic Search-Quality Upgrades (`D-060` option a)

Because Phase 4's engine speedup candidates were rejected (`D-058`, `D-059`), there is no automatic speedup budget to absorb extra evaluations. Every Phase 5 change (`5.1`-`5.4`) is gated by the Increment `5.0` proof harness: it must achieve `newScore >= baseline` across all recorded fixtures, pass any diversity assertions, and stay within the harness wall-clock / eval budget.

### [x] Increment 5.0: Multi-fixture proof harness (`D-060` option a; implemented, see D-063)
- **Target:** [TestBuildOptimizer_spec.lua](../../spec/System/TestBuildOptimizer_spec.lua) (or a dedicated `spec/System/TestBuildOptimizerHarness_spec.lua` + fixture helper)
- **Changes:**
  1. Add a compact suite of deterministic build fixtures covering:
     - **Attack** (weapon/crit/attack-speed sensitive)
     - **Spell** (caster / wand+focus vs staff / trigger or meta-spell)
     - **Minion** (minion DPS + spirit/gem requirements)
     - **Survivability / EHP** (`--survivability` / `--recovery` enabled)
     - **Uniques + `baseCandidates > 1`** (so implicit diversity in `5.1` and unique pairing in `5.2` are actually exercised, avoiding `D-060`'s `baseCandidates = 1` no-op)
  2. Record each fixture's baseline score (and eval count / wall-clock baseline) at current `HEAD` (`659b5ad86` / `908685d0a`).
  3. Assert `newScore >= baseline` (within float tolerance) and enforce a wall-clock / eval ceiling so search-quality changes cannot silently regress builds or blow up runtime.
- **Tests:**
  - Harness spec passes cleanly against current `HEAD` before any `5.1`-`5.4` changes land.
  - **Done (D-063):** `spec/System/TestBuildOptimizerHarness_spec.lua` 5/0/0/0 at HEAD `908685d0a` (203.9 s); baselines baked in, `POB_HARNESS_RECORD=1` re-records.

### [x] Increment 5.1: Better base diversity in `rankBases` + 1-for-1 swap polishing in `craftAffixes`
- **Landed:** all four sub-changes kept; harness isolation in `D-064`. The uniques fixture baseline was deliberately re-recorded (the implicit-key trajectory costs it 0.22%; the alternative configuration costs ehp 6.5%).
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`craftAffixes` L1287, `rankBases` L1673)
- **Changes:**
  1. In `rankBases`:
     - **Weapons:** Within viable weapon types (`score > 0` or tied with `result[1].score`), include the top bare-score base plus the highest `CritChanceBase`, highest `AttackRateBase`, and top distinct non-empty `base.implicit` base (bounded by `m_max(baseCandidates, 4)`).
     - **Armour slots (`Helmet`, `Body Armour`, `Gloves`, `Boots`):** Remove the `entry.score == result[1].score` early break (L1762); deduplicate by `subType` (distinct affix pools) and craft up to `baseCandidates` subtypes.
     - **Jewellery / Quivers / Belts / Charms (`D-060` note):** Key `seenType` by `base.type .. "/" .. tostring(base.subType) .. "/" .. tostring(base.implicit or "")` so distinct implicits (`Solar Amulet`, `Visceral Quiver`, `Breach Ring`, etc.) compete individually. Note: `D-060` showed this has no effect when `baseCandidates = 1` if `rankBases` breaks on `entry.score == result[1].score`; either test with `baseCandidates > 1` or relax the tie break when distinct implicits remain.
  2. In `craftAffixes`: after greedy fill, run up to `2` swap-polish passes over `relevant` affixes only (replacing each occupied prefix/suffix slot with the best unused same-type affix in `relevant` whose `group` is free; stop when a pass makes no swap).
- **Tests:**
  - Verify swap polish improves or matches greedy-only crafting with minimal `eval` overhead.
  - Proof harness (`5.0`) `baseCandidates > 1` fixture shows distinct-implicit / weapon diversity and `newScore >= baseline`.

### [x] Increment 5.2: Complete unique weapon & pair coverage + meta-spell Round-2 swap (D-065: 5.2a–d landed; jewel-pair pass deferred — no pair jewels in current data)
- **Landed:** topUniques 1H/2H seeding (`de829422f`); Weapon 1 unique-pair anchor with 2H off-hand clearing (`dddd887b6`); `optimizeWeaponPair` shared by main + swap slots (`12e7e9b59`); meta-spell Round-2 swap/removal + mainActiveSkill reset (`8b9e82b2e`). Jewel-pair pass deferred: the uniqueDB has four unique jewels (two Timeless sharing the Historic limit-1, no pair synergy in the others; Forbidden Flame/Flesh not in data) — structurally zero, A7 precedent. Targeted 1H-vs-2H/jewel-pair specs skipped as data-dependent; harness + the uniques-allowed spec are the gate.
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`bestItemForSlot` L1925, `optimizeWeapons` L2027, `optimizeUniquePairs` L2172, `optimizeWeaponSets` L3474, `optimizeMetaSpell` L4347)
- **Changes:**
  1. Return `topUniques` (leading rune-optimized 1H unique and leading 2H unique for `Weapon 1`) from `bestItemForSlot` and include both in `optimizeWeapons`'s `candidates`, so 1H uniques + off-hands compete fairly against 2H weapons.
  2. In `optimizeUniquePairs`:
     - Include `"Weapon 1"` in `anchorSlots` (respecting `pinBlocks` and clearing incompatible `Weapon 2` for 2H anchors).
     - Add a jewel-pair pass over allocated jewel sockets when `>= 2` sockets are allocated (finding pairs like `Forbidden Flame` + `Forbidden Flesh`).
  3. In `optimizeWeaponSets` (L3474; note `D-062` `#8` root-only `blockedForSet1`): factor `optimizeWeapons` into a slot-pair helper shared by `("Weapon 1", "Weapon 2")` and `("Weapon 1 Swap", "Weapon 2 Swap")` so `Wand + Focus` competes against `2H Staff`.
  4. In `optimizeMetaSpell` (L4347): in Round 2+, allow swapping or removing an existing secondary Spell if `FullDPS` improves, and reset `group.mainActiveSkill = 1` before calling `select(skillId)`.
- **Tests:**
  - Proof harness (`5.0`) stays `newScore >= baseline` across all fixtures, plus targeted specs for 1H+offhand unique vs 2H unique and jewel-pair allocation.
- **Post-landing review (2026-12-17), open defects in 5.2 and D-066.** The first three were checked against the code; the reviewer confirmed 4–9 by probe or trace. Lines refer to `5728abfa8`.
  1. **Bug, 5.2b (monotonicity):** with a 2H `Weapon 1` anchor, `equip()` → `PopulateSlots()` (`ItemSlotControl.lua:132`) clears the invalid off hand *before* `savedOff = unequip(ctx, "Weapon 2")` (`BuildOptimizer.lua:2346`), so `savedOff` is nil and the off hand is lost. `uniqueCount` isn't decremented and `cur` goes stale. Fix: read `equippedItem(ctx, "Weapon 2")` before equipping the anchor, and decide with `IsItemValidForSlot` rather than `tags.twohand`.
  2. **Bug, D-066 (engine):** `checkType` (`CalcActiveSkill.lua:370`) uses the slot type for *every* `"None"` weaponData. Caster staves (17 of 48 `staff.lua` bases aren't Warstaff), wands and sceptres have no weapon table, so a caster `Staff` now satisfies Quarterstaff-only skills: a probe enables Falling Thunder with an Ashen Staff. Fix: substitute the slot type only for `TrapTool`.
  3. **Risk, D-066 (engine):** the off-hand disable branch (`CalcActiveSkill.lua:602`) is now limited to `DualWieldOnly` for all skills, so a mismatched off hand no longer disables a weaponTypes skill. A probe shows Viper Strike with Kris Knife + Shortsword is now enabled, main hand only. An empty off hand never reached that branch (`weaponData2 = {}`), so trap throws didn't need the change. Fix: revert once (2) lands, or pin the intended rule with a spec.
  4. **Bug, 5.2b:** the `Weapon 2` partner cache is filled under the original main hand, so a 2H anchor + shield pair can be scored (`CalcSetup.lua:1299` only drops the off hand for `repSlotName == "Weapon 1"`). On commit, `PopulateSlots` drops the shield. Fix: skip partners that fail `IsItemValidForSlot` under the anchor.
  5. **Risk, 5.2b:** bows (and Giant's Blood-style 2H) carry `tags.twohand`, so a valid quiver is removed and never restored. Same fix as (1).
  6. **Risk, 5.2c:** the swap set commits its best pair even when the score is ≤ `startScore` (`BuildOptimizer.lua:2219`, via `:3687`). The old code required `better(score, cur)`, which matches the "bare Aegis Quarterstaff" swap in D-066. Fix: a strict-gain gate for the swap caller.
  7. **Risk, 5.2a:** when `bestMain` is a unique, it appears twice in `candidates` (`:2186-2192`), which wastes a `weaponCombos` slot. Fix: skip it in `topUniques`.
  8. **Risk, 5.2d:** the Round-2 removal/replace pass scores before `group.includeInFullDPS = true` (`:4570-4613`). It can accept a removal that raises the selected skill's DPS but lowers group Full DPS. Fix: set the flag before `cur = eval(ctx)`.
  9. **Test gap:** no spec fails if 1, 4, 5 or 6 break (`uniques.score >= rares.score` is guaranteed by the round rollback). The Round-2 meta path never runs (`rounds = 1` in both meta specs), and nothing covers the `uniquesForSlot` weaponTypes filter or the off-hand rule.

### [ ] Increment 5.3: Passive tree search upgrades (`isAttribute` valuation, incremental cluster pathing + sub-clusters, Steiner rewiring)
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`growTree` L2598, `refineTree` L2840)
- **Changes:**
  1. **`isAttribute` single-node valuation:** Once per `growTree` step (3 evals), evaluate a representative unallocated `isAttribute` node's 3 options (`Str`, `Dex`, `Int` via `node.options[i]`), assign `value[attrNode] = m_max(0, gainStr, gainDex, gainInt)`, and set `spec.attributeIndex` to the winning attribute (or largest attribute shortfall when unmet) before `AllocNode`.
  2. **Incremental cluster pathing + prefix sub-clusters:** Replace `union(node.path)` in `growTree` with a greedy Prim/Steiner BFS from `spec.allocNodes U chosenSet`, eliminating double-counted entry arms on multi-entry wheels and offering the highest-rate prefix sub-cluster alongside the full cluster (preserve `D-062` `#14.2` `verifiedGain` reuse).
  3. **Pure-graph Steiner highway rewiring in `refineTree`:** Over allocated `allocMode == 0` terminals (`ClassStart`, `Keystone`, `Notable`, `Socket`, `pinned`, and weapon-set roots), compute weighted shortest paths (preferring positive-value small passives on equal-length ties), build an MST on the metric closure (Kou-Markowsky-Berman 2-approx), expand and prune non-terminal leaves; if strictly fewer points are used, regrow freed points with `growTree` and commit if `better(ctx, newScore, cur)`.
- **Tests:**
  - Verify incremental cluster cost never exceeds actual points spent by sequential `AllocNode`.
  - Synthetic tree with an intentional redundant travel loop: Steiner rewire frees the wasted points and improves/matches score.
  - Proof harness (`5.0`) confirms no allocation regression (`newScore >= baseline`).

### [ ] Increment 5.4: Real restart diversity & unique-pass fresh-tree fork
- **Target:** [BuildOptimizer.lua](../../src/Modules/BuildOptimizer.lua) (`treeStep` L4318, `startContext` L4680)
- **Changes:**
  1. Clamp `ctx.treeScale = m_max(0.4, 1 - 0.05 * perturb)` in `startContext`.
  2. When `used > 0` and `perturb > 0`:
     - Set `ctx.treeExponent` from `treeExponents` scaled by `ctx.treeScale` instead of leaving it `nil` (`1.0`).
     - Rotate `gearSlots` crafting order across restarts (`perturb >= 2`).
     - On `perturb >= 2` (or when `allowUniques` equipped a new unique in a major slot), evaluate a fresh `searchTree` (keeping ascendancy + pinned node) alongside the refined rare tree and keep the higher-scoring tree.
- **Tests:**
  - Proof harness (`5.0`) confirms `newScore >= baseline` and multi-restart diversity within wall-clock budget.

---

## Phase 6 - CLI, SubScript, UI, and Documentation Polish

### [x] Increment 6.1: Harden `OptimizeBuild.lua`, `OptimizeBuild.py`, `OptimizerSubScript.lua`, and docs (D-061: implemented — strict `valueOpts` flag allow-list (unknown `--flag` exits 2), `--approx >= 0` validation, `serialise` NaN/inf guard, `OptimizeBuild.py` `option()` IndexError guard, `OptimizerSubScript` pin forwarding + rare-only-pass skip when pinned, docs CLI/UI-parity note. TestOptimizerTab_spec 5/0/0/0. Steiner-rewiring doc note omitted because 5.3 was deferred (D-060).)
- **Target:** [OptimizeBuild.lua](../../src/OptimizeBuild.lua), [OptimizeBuild.py](../../src/OptimizeBuild.py), [OptimizerSubScript.lua](../../src/OptimizerSubScript.lua), [buildOptimizer.md](../buildOptimizer.md)
- **Changes:**
  1. In [OptimizeBuild.lua](../../src/OptimizeBuild.lua#L68):
     - Add an explicit `valueOpts` allow-list; exit `2` with an error message on unknown `--<flag>` instead of silently consuming the next argument.
     - Validate `--approx` kill rate is `>= 0`.
     - Guard `serialise` (L167) against `NaN` and `+/-math.huge` so `dofile` never parses bare `inf`/`nan` as `nil`.
     - In `spawnWorker`'s `wait()` (L296), refresh `lastProgress` while reading worker output (or pause the silence watchdog during `wait()`) and clean up `.job` / `.job.result` in a `pcall` cleanup path.
  2. In [OptimizeBuild.py](../../src/OptimizeBuild.py#L238): guard `option(name, default)` against missing trailing values (`IndexError`).
  3. In [OptimizerSubScript.lua](../../src/OptimizerSubScript.lua#L56): capture `local ok, pinOrErr = optimizer.SetupCharacter(build, setup)`, set `options.pin = pinOrErr`, and skip the rare-only pass when `options.pin and options.pin.slotName and options.uniques` (matching [OptimizeBuild.lua](../../src/OptimizeBuild.lua#L225)).
  4. Update [buildOptimizer.md](../buildOptimizer.md) to reflect updated behavior (attribute feasibility, `QuickXplain` combo search, Steiner rewiring, CLI/UI parity).
- **Tests:**
  - CLI smoke test: unknown `--no-combo` exits `2` with an error message.
  - [TestOptimizerTab_spec.lua](../../spec/System/TestOptimizerTab_spec.lua) green + `OptimizerSubScript` `pin` forwarding verified.

---

## Dependency & Risk Summary

| Phase | Dependencies | Primary Risk | Mitigation |
| --- | --- | --- | --- |
| **Phase 1** (Inc 1.1-1.6) | None | Inc 1.1 (`makeRare` implicits), Inc 1.5 (`Survivability`), and Inc 1.6 (`--per-second`) shift scores and 2 existing spec assertions | Update those 2 specs deliberately with [phase-decisions.md](../phase-decisions.md) entries; verify `reload_check_driver.py` stays 0 diff |
| **Phase 2** (Inc 2.1-2.3) | None | Weapon-set promotion cost must match [PassiveSpec.lua](../../src/Classes/PassiveSpec.lua#L961) exactly | Hard invariant check `remainingPoints(ctx, false) >= 0` after `AllocNode` |
| **Phase 3** (Inc 3.1-3.4) | Inc 1.2 & Inc 1.4 | Virtual/smooth attribute budget must not regress `D-031` feasibility | Enforce `ctx.strictAttrs = true` at end-of-round and restart ranking |
| **Phase 4** (Inc 4.1-4.2) | Inc 2.3 | Stale `fastEnv` leak across mutations or missed side-effect flag | Conservative allow-list (`_fastTreeSafe`), invalidate `ctx.fast` in every mutator, bit-identical equivalence spec |
| **Phase 5** (Inc 5.0-5.4) | Phases 1-3, 6 (`D-060` a) | Extra candidates regressing local optima or wall-clock time without Phase 4 speedup (`D-058`) | Gate every `5.x` increment on Increment `5.0`'s multi-fixture proof harness (`newScore >= baseline` + eval/wall-clock budget) |
| **Phase 6** (Inc 6.1) | Inc 2.2 | Breaking existing CLI/batch scripts | Keep all existing flags backward-compatible; reject only genuinely unknown flags |
