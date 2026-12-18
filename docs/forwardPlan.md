# Forward plan — optimizer fixes, upstream 1.0 sync, gap phases

**Written 2026-12-17.** Branch `build-optimizer` @ `5728abfa8` (+ docs). Upstream reference:
`upstream/dev` @ `3d6df1a66` (release 0.26.0), 127 commits ahead of merge base `97b8e1d34`.

**Updated 2026-12-17 (evening):** Phase U is merged. `build-optimizer` @ `ce3b38f4d` (merge `4755d5a41`,
review fixes `43ddd6bee`; these are the SHAs after the co-author rewrite, older notes cite `dea212e5a` /
`0148b3572`). What is still missing for a complete PoE2 1.0 implementation, measured on the merged
tree, is in [1.0 completeness](#10-completeness--what-is-still-missing).

This is the single forward plan. It supersedes and replaces, with the full text preserved in
[archive/](archive/):

| Archived | Was |
|---|---|
| [buildOptimizerReviewPlan.md](archive/buildOptimizerReviewPlan.md) | increment log 1.1–6.1 + the 2026-12-17 review findings (full traces) |
| [calculationGapsPlan.md](archive/calculationGapsPlan.md) | the Nov/1.0 censuses + G0–G7 full text |
| [phase2-phase3-plan.md](archive/phase2-phase3-plan.md), [phase2-plan.md](archive/phase2-plan.md), [phase3-plan.md](archive/phase3-plan.md) | pre-1.0 phase plans |

Still live beside this plan: [phase-decisions.md](phase-decisions.md) (decision log D-001…D-069),
[uiTestPlan.md](uiTestPlan.md) (automatic UI walk: every view and control, screenshots; Phase T below),
[approximationModel.md](approximationModel.md) (the shipped Approximations toggle's design — moved
out of the archive 2026-12-17 because `ConfigOptions`/`CalcTools` cite it),
[calcOffenceFixPlan.md](calcOffenceFixPlan.md) (open items: L14 Nebuloch ruling D-042, L19 blocked on
*its* F1 D-043, U3 = Phase U below; F1a/F1b/F2 waited on U3 and are unblocked now, see
[1.0 completeness](#10-completeness--what-is-still-missing)), and the reference docs
([buildOptimizer.md](buildOptimizer.md), [buildOptimizerRuns.md](buildOptimizerRuns.md),
[calcOffence.md](calcOffence.md), [addingSkills.md](addingSkills.md), [addingMods.md](addingMods.md),
[modSyntax.md](modSyntax.md), [rundown.md](rundown.md), [speedrunDps.md](speedrunDps.md)).

**Standing goal (directive, 2026-12-07):** every window moves at least one of the three optimizer targets —
highest-DPS build, overall best build (score with survivability weight), tankiest build. The census
numbers below justify the order: the engine cannot score what it cannot read, and the biggest reader
of 1.0 wording is upstream.

---

## Phase F — fix the review findings (before anything else)

**Status: LANDED 2026-12-17 (D-067).** Suite 1379/0/0/0, per-fix reload rc=0 (baseline updated — the six Cluster Trap fixtures now recalc enabled). RF6 and RF8 needed no code change; see D-067 for the per-finding dispositions.

The 2026-12-17 independent review of Inc 5.2a–d + D-066 found nine defects; findings 1–3 were
re-checked against the code, 4–8 rest on the reviewer's probes (trace before patching). Full traces:
[archive/buildOptimizerReviewPlan.md](archive/buildOptimizerReviewPlan.md) (search "Post-landing review").

**Process rules for the increment (agreed 2026-12-17):**
- Every spec must **fail on today's code first** (red-then-green). The reviewer's probe specs are the
  vehicles. A spec that passes before the fix is not a check. Exception: finding 7 folds into the
  existing 5.2a spec as an assertion, no separate spec.
- Targeted spec after each fix; **gate once per increment** at the end (targeted specs, harness,
  reload per-fix, full suite, proof harness) — not per fix.
- Fix order is coupled-pair order: RF2 → RF3 → RF1+RF5 → RF4 → RF6 → RF7 → RF8 (RF9 is spec-only).

**Numbering note:** RF# = review-finding numbers in this plan. `calcOffenceFixPlan.md` has its own
unrelated F1–F5 / U1–U3 / G1–G5 series; its "L19 blocked on F1" means *that* F1, and its U3 is the
same work as Phase U below.

| # | Finding (one line) | Fix | Spec vehicle |
|---|---|---|---|
| RF2 | D-066 slot-type substitution (`CalcActiveSkill.lua:370`) applies to every weapon without a weapon table — caster staves (17 of 48 staff bases aren't Warstaff), wands, sceptres — so a caster staff now satisfies Quarterstaff-only skills (Falling Thunder + Ashen Staff enabled). | Restrict the substitution to `TrapTool`. Stands on its own reasoning; if the upstream trap model wins at merge time (Phase U) this code becomes dead and must not be re-applied by hand. | Caster staff fails a Quarterstaff skill; trap tool still passes. |
| RF3 | Off-hand disable narrowed to `DualWieldOnly` for all skills (D-066); Viper Strike + Kris Knife + Shortsword now enabled main-hand-only. Upstream `3d6df1a66` still uses `(DualWieldOnly or weapon2Info)` (`CalcActiveSkill.lua:581`) — settled, no fetch needed for the decision (fetch anyway as a cheap check). | Revert to the pre-D-066 rule; pin the intended behaviour. | Viper Strike + Kris Knife + Shortsword is disabled again. |
| RF1+RF5 | Off hand lost when a 2H unique (or bow) is tried in Weapon 1: `PopulateSlots` clears the invalid off hand before `savedOff = unequip(...)` (`BuildOptimizer.lua:2346`) → nil saved, never restored, monotonicity broken; bows lose a valid quiver. | One diff: read `equippedItem(ctx, "Weapon 2")` **before** equipping the anchor; decide with `IsItemValidForSlot`, not `tags.twohand`. | 2H-unique anchor keeps the off hand; bow anchor keeps the quiver. |
| RF4 | Weapon-2 partner cache filled under the original main hand → a 2H anchor + shield pair can be scored (`CalcSetup.lua:1299` only drops the off hand for `repSlotName == "Weapon 1"`); on commit the shield is dropped. | Skip partners that fail `IsItemValidForSlot` under the anchor. | 2H anchor + shield never scored. |
| RF6 | Swap set commits its best pair even at score ≤ `startScore` (`BuildOptimizer.lua:2219` via `:3687`); old code required `better(score, cur)` — this is the "bare Aegis Quarterstaff" mechanism from D-066. | Strict-gain gate for the swap caller. | Swap pair commits only on strict gain. |
| RF7 | When `bestMain` is a unique it appears twice in `candidates` (`:2186-2192`), wasting a `weaponCombos` slot. | Skip it in `topUniques`. | Assertion inside the 5.2a spec. |
| RF8 | Round-2 meta removal/replace scores before `group.includeInFullDPS = true` (`:4570-4613`) — can accept a removal that lowers group Full DPS. Round-2 meta never runs in any spec (both meta specs use `rounds = 1`). | Set the flag before `cur = eval(ctx)`. | New spec with `rounds ≥ 2` exercising the Round-2 path. |
| RF9 | The `uniquesForSlot` weaponTypes pool filter (D-066 part 2) has no spec pinning it — flagged by the review's test-gap finding, missed by the F table on first write. | Spec only; code change only if the filter is found broken. | Weapon-1 unique pool for a trap skill excludes wrong-type weapons. |

Finding 9 (test gap) is covered by the specs above plus RF9: no defect class stays unasserted
after this lands.

**Gate artifacts:** targeted specs green → harness 5/0/0/0 → reload per-fix rc=0 → full suite
1375/0/0/0 → proof harness `newScore >= baseline` across 5.0 fixtures. Commit as one grouped
increment (docs included); LF-normalise before commit (autocrlf) and verify the committed blob.

## Phase G0 — census tooling (runs before Phase U)

**Status: LANDED 2026-12-17 (D-068).** Fork census 1,333 instances / 825 templates (upstream
1,746 / 1,012); cross-probe: upstream closes 241 fork lines (179 of them tree lines), residual
1,167 lines / 700 templates; dead-mod census: 322 dead candidates over 939 cache lines out of a
1,130-name universe. Outputs: [census/summary.md](build-optimizer/census/summary.md).

Small, and Phase U's verify step depends on it: the merge gate needs a census delta and a fresh
census, and the portable census that produced the 1,367 / 215 / 1,344 numbers currently exists
only in the reviewer's session scratchpad. **First task: put that census into the repo** (script +
its output), then:

- Skip non-modifier tree lines the way the unique loop does (26 "Grants Skill: …", 8
  "Select …"/"Enables a set of passives" — track under G5).
- Report distinct templates (numbers → `#`) next to line instances; one template covers 10–20 nodes.
- Dead-mod census: record every mod name `ModStore` queries (`Sum`, `More`, `Flag`, `Override`,
  `List`, `Tabulate`) while the 5.0 proof-harness fixtures run, then list cache names never
  queried. The check must include a newly added ModParser name without a consumer.

## Phase U — upstream 1.0 sync (G1; merge strategy is a user decision)

> **Status 2026-12-17:** merged into `build-optimizer` (FF → `0148b3572`, now `43ddd6bee` after the co-author rewrite; user directive — landed ahead of the verify-triple gates). Remaining: full-suite re-run on `0148b3572` (last full run predates the review fixes) + the three reviewer probes (Walking Calamity / Toxic Domain / Seething Metal) not re-run after fix v2; reload-check baseline review (~2800-line diff: 1.0 data, trap weapon model, `ActiveTrapLimit` 15→5) then deliberate baseline update; census delta; 5.0 proof harness; then the D-069 open items. Itemised, with the measured census delta (50 merge regressions), in [1.0 completeness → Phase U close-out](#phase-u-close-out-do-before-any-g-work).

**Established facts (verified 2026-12-17 against `upstream/dev` @ `3d6df1a66`):**

- `shadow_1_0.lua` contains **no `statMap`** — there is no per-gem wiring inside the mirror to
  move. (An earlier draft of this plan claimed otherwise; that premise was wrong.)
- D-030's Eclipse wiring lives in ordinary code (`CalcTriggers.lua`, `CalcPerform.lua`,
  `Gems.lua`) — it arrives through the merge as code conflicts, not as a data move.
- D-031's Cluster Trap cooldown / stored uses: upstream's export already carries `storedUses`.
- The fork's 15/22/23-line edits to `sup_dex/int/str.lua` are hand-applied 1.0 patch-note changes
  (Ambush→Find Weakness, Arcane Surge 100%→40%) that upstream's real 1.0 export supersedes.
- Upstream's exporter **does** emit `weaponTypes` (`src/Export/Scripts/skills.lua`). Of the 34
  mirrored Shadow skills, 23 carry exactly our `weaponTypes`; the 11 that differ are all
  trap-related — upstream gives trap throws no `weaponTypes`, and Eclipse / Engulfed in Darkness
  `None` where we have `TrapTool`. (Cluster Trap + Viper Strike spot-checked; the full 34-skill
  diff is merge work, not a prep question.)
- Upstream has **no `shadow_1_0.lua`**; its Shadow skills live in the `act_*` / `other.lua`
  exports. There are no "export templates" on our side containing 1.0 Shadow skills — those
  arrive with the merge itself.

**Prep = one data decision + a diff sweep (no template-move step):**

1. **Trap data-model decision (the only open question).** Fork: `type = "TrapTool"`, no weapon
   table, D-027 ExileData names ("Mechanised Trap"). Upstream 1.0: `type = "Trap"` with a full
   `weapon = {...}` table and `twohand` tags ("Basket Trap", "Clay Trap"). If upstream's model
   wins, the TrapTool fallback in `CalcActiveSkill` becomes dead code after the merge and the
   TrapTool `weaponTypes` entries go with it. RF2 is still right now (live regression), but must
   not be re-applied by hand at merge time. **On the G1 conflict list.**

   > **DECIDED 2026-12-17 (user): upstream model wins — the engine uses weapon stats.** Take
   > upstream's `weapon={...}` table + `type="Trap"` + the `weaponTypeInfo["Trap"]={oneHand=false,
   > melee=false,flag="Trap"}` entry (our Data.lua:611 has no Trap/TrapTool entry today — traps run
   > on the unarmed fallback and contribute no weapon stats). Combine the fork-only extras as
   > cleanly as possible (legacy bases, socketLimit, per-base implicits, D-027 ExileData names).
   > Flip the skill `weaponTypes ["TrapTool"]→["Trap"]` in shadow_1_0.lua. RF2's TrapTool fallback
   > goes inert at the swap (weaponData.type becomes "Trap", not "None") — leave it, do not re-apply.
2. **Diff sweep of hand edits vs upstream's export:** for each fork-only skill-file edit
   (`shadow_1_0.lua` entries, `sup_*.lua` lines), drop what upstream supersedes and port only
   what's left.

**Merge:**

- Fresh branch cut from HEAD **after Phase F lands**. Do **not** reuse `sync-upstream-2026-12-14`:
  it sits at `e501b5d6d` (D-035 docs), 64 commits behind HEAD, and buys nothing over a fresh cut.
- Merge `upstream/dev` (recommended over cherry-picking 127 commits — same data conflict at the end,
  more work). Known conflicts: `CalcOffence` / `CalcPerform` / `CalcDefence` / `ModParser` (fork
  +1,101/+1,226/+192/+416 vs upstream +863/+354/+81/+335); `shadow_1_0.lua` has no upstream
  counterpart — port the fork-only Shadow entries into upstream's `act_*`/`other` layout or keep
  the mirror as an additive file (user decision); Darkness→Nightguard rename `842083ca7` touches
  D-030 code; Guard model vs our UseApproximations-gated MAX model; upstream's third weapon set
  `6d9679822` vs the swap-set logic; the trap bases from prep step 1.
- **Verify:** the triple (full suite green, `reload_check_driver.py` FAILURES 0, census delta equal
  to exactly what was touched) + the 5.0 proof harness + a fresh census — all needing **Phase G0**
  done first. Expected: upstream closes 215 of the fork's 1,367 unreadable lines; residual ≈ 1,344
  line instances / 821 distinct templates on the larger 1.0 data set.

**User decision points:** merge vs cherry-pick (rec: merge); trap-model winner (prep step 1);
`shadow_1_0.lua` disposition.

## Phase G — gap work after the sync

Full census, tables and per-phase detail:
[archive/calculationGapsPlan.md § Re-measure and forward plan](archive/calculationGapsPlan.md#re-measure-and-forward-plan-10-era-2026-12-17).
**Execution order (from the archived plan):** G0 (above, before Phase U) → Phase U (= G1) →
G4 census + G2 → G3 Surpassing → G5 → rest of G3 → G6 → G7. The table below is alphabetical,
not the order. **Superseded 2026-12-17:** the sizes in this table are pre-merge estimates; the
measured sizes and the updated order are in [1.0 completeness](#10-completeness--what-is-still-missing).

| Phase | What | Size / first step |
|---|---|---|
| G2 | Parser pass on 1.0 wording, ranked by template frequency | ~821 templates post-G1; Surpassing/Slow Magnitude/Ambush/Impale-magnitude top the list |
| G3 | 1.0 mechanic families (engine work) | Surpassing chance first (99 lines: `floor(c/100) + frac(c/100)` shared rule), then Shades, Impale, Boosted, Fragment/Detonation |
| G4 | Gems after the 1.0 export: rerun both censuses with NoCalc applied; wire the clear Shadow-stat candidates (contingency trap limit, infinite poison stacks, impale-on-hit, ambush chains, dual-wield projectiles) | 43 new Shadow stats |
| G5 | Tree mechanics that aren't modifiers: Warband choice, Weapon Mastery selection, 26 "Grants Skill" nodes, 12–16 unreadable keystones | design decisions each |
| G6 | Dead mods (parse but nothing reads) + misparse sweep on the 1.0 cache | ~182 candidate names, none confirmed |
| G7 | Items beyond affixes: 1.0 uniques once upstream's generator lands, third weapon set, trap crafting, Hand Wraps | rides on G1 |

## 1.0 completeness — what is still missing

Measured 2026-12-17 on the merged tree (`src` of `43ddd6bee`, the same as `ce3b38f4d`). These
numbers replace the pre-merge estimates in Phase U and in the G table. Census outputs:
[census/gaps_merged.tsv](build-optimizer/census/gaps_merged.tsv) and
[census/merge-regressions.tsv](build-optimizer/census/merge-regressions.tsv).

### Measured state

| Area | Merged tree | Before (D-068) |
|---|---|---|
| Unreadable modifier lines | **1,307 lines / 797 templates** | fork 1,333 / 825; post-merge estimate 1,167 / 700 |
| … by source (lines) | unique 304, notable 292, affix 225, small passive 198, ascendancy 159, rune 113, keystone 16 | |
| Entries with ≥ 1 unreadable line | keystones 11/38, ascendancy 111/480, notables 239/1,066, small 194/3,305, uniques 190/443, item affixes 98/2,672, jewel 23/398, flask 24/78, charm 19/51, desecrated 58/443, corruption 4/127, rune/soul core 111/686 | |
| Merge regressions (lines unreadable now that a parser read before) | **50**: 23 that upstream's parser reads (20 templates), 27 the fork read before the merge | none expected |
| Gem stats with no calculation (not in `SkillStatNoCalc`) | **868 active / 397 support** stat names; 369 of 448 skill gems and 307 of 657 support gems carry one | 402 / 263 (8 Dec census) |
| Dead-mod candidates | **331** (991 cache lines; universe 1,155 names) | 322 (939 cache lines) |
| Fixtures on an old tree | 2 of 11 `src/Builds` fixtures still on tree `0_5` (both Lightning Arrow Deadeye) | |
| Unique list | 443 entries, the same count as before 1.0 | |

The estimate of 1,167 was low because it came from template set operations. Those count a 1.0
line as "read" when its template just didn't occur in the fork's data. The measured figure is the
real one: the fork's parser reads 462 of the 1,746 lines upstream can't read; the remaining 1,284
plus the 23 regressions make the 1,307.

### Phase U close-out (do before any G work)

1. **Full suite on HEAD.** The last full run (1659 ok / 5 fail, fixed afterwards) predates the
   review fixes; only targeted specs ran since.
2. **Reviewer probes as specs:** Walking Calamity, Toxic Domain and Seething Metal must optimize to
   a score (they returned nil before the `chooseGroupSkill` fix, which nothing pins yet).
3. **Fix the merge regressions** in `merge-regressions.tsv`. **DONE 2026-12-18 (`87d0e7e8e`):** the list of 50 was a template set-difference, not a re-parse of each line; only 8 were real (5 Darkness, 3 Ignite wording). 22 lines fixed in total; the remaining 28 were never read by either side and are tracked under G6/G7 (7 data gaps, 2 deliberate, 19 unmodelled mechanics). Duplicate-key scan added to `--gaps --selftest`.
   - First suspect: duplicate keys in ModParser's tables. In a Lua table constructor the later key
     wins silently; that is how the fork's Guard lines shadowed upstream's (D-069). Add a
     duplicate-key scan of `specialModList`, `modNameList`, `modTagList` and `preFlagList` to
     `--gaps --selftest`.
   - 8 "+N to Maximum Darkness" lines are unreadable (5 tree, 3 affix; the fork read the 5 tree
     lines before). The 1.0 data still says Darkness while upstream renamed the pool to Nightguard;
     decide whether Darkness maps to Nightguard or stays its own pool (ties to item 6f).
   - Lost fork patterns: "Target: Cadigan's Forge" (4 ascendancy lines), "Increases and reductions to
     Projectile speed also apply to Projectile Damage" (3), "Physical Damage from Hits also Contributes
     to Shock Chance", "Bleeding Enemies you Kill with Hits Shatter", "Inflicts Bleeding on Hit", and more
     in the tsv.
   - Data, not parser: 5 unique lines are raw mod IDs (`UniqueMaximumValour1`, `UniqueValourAlwaysMaximum1`,
     `UniqueColdDamageOnWeapon1`, `UniqueCriticalsCannotConsumeImpale1`, `UniqueEnemiesInPresenceMonsterPower1`)
     that the 1.0 `ModItem` data no longer defines; the uniques still reference them, e.g.
     `Uniques/body.lua:515`, whose pre-1.0 text was "-20 to maximum Valour". Upstream has the same gap.
     "Cast Level 20 Fire Burst on Hit" and "Triggers Level 20 Spectral Spirits when Equipped" stopped
     parsing because neither skill is in the 1.0 skill data. Update or retire those items.
4. **Reload-check:** review the ~2,800-line diff per fixture, then update `baseline.txt` on purpose
   with a decision entry. Decide the two `0_5` fixtures: convert to `1_0`, or keep as old-tree coverage.
5. **5.0 proof harness:** `newScore >= baseline` can't hold across a data change. Re-baseline on 1.0
   data and record the new baselines in a decision entry.
6. **D-069 open items**, each closed or decided:
   - a. One Guard model: the fork pool and upstream's `sharedGuardAbsorb` both run; the fork's
     "also grants N guard" key still shadows upstream's.
   - b. One Monster Power model: upstream's config (default 20, shown only for Meta skills) feeds
     Armour Break and Enduring Impact, while enemy rarity feeds Glory. Show the option to every consumer.
   - c. Coursing Current: the 1.0 stat is "on Shock **or Electrocute**", the model is Shock only.
   - d. Slowing Potency: "increased" and "reduced" parse to two mod names that are multiplied, not added.
   - e. `ActiveMineLimit` is 0 (no 1.0 constant). Check whether 1.0 has mines at all; hide or remove.
   - f. Eclipse as a Stealth source and the Nightguard-only drain pool are fork decisions (D-016,
     D-030) not checked against the game.
   - g. Elemental Storm `TriggerOverlaps` has no cap (data: `number_of_tornados_allowed` = 50).
   - h. Corrupted Cry: the 1.0 Corrupted Blood stat `skill_corrupted_blood_amount_to_apply` is unmapped
     here and upstream; the spec is `pending`.
   - i. Restore spec coverage for summing two damaging Spells under one meta skill. The
     `FullDPS >= CombinedDPS` loosening removed it.
7. **One cleanup increment for code that 1.0 made dead:** SkillStatMap keys of the retired trigger
   stats and `instanceLimit`; the Mirage block in CalcOffence and the mirage reads in
   BuildOptimizer; BuildOptimizer's "rules only run with approximations" gate, which is stale for
   Elemental Storm/Expression; CalcDefence's fork BASE-only `output.Nightguard`, which upstream
   overwrites; the "Reserved Nightguard" config, which the EHP pool ignores; the "Darkness" wording
   in the `approxStealthEntriesPerSecond` tooltip. Gate: suite + reload-check.
8. **Housekeeping (user decision):** remove the `PoB2-sync-1.0` worktree and the merged
   `sync-upstream-1.0` branch, the superseded `sync-upstream-2026-12-14` worktree, and the parked
   `shadow_1_0.lua` copy in `PoB2-sync-1.0-parked`.

### Re-scope of the G phases

- **G2 (parser):** 797 templates. The biggest ones: Remnant collection range (21 lines), Aftershock
  Surpassing for Slams (17), Slow Magnitude (17), Ambushing damage (16), Pierce Surpassing (14), bow
  extra-projectile Surpassing (14), Impale magnitude (13), Shade maximum Life (13), Pin duration (12),
  extra Combo (11), Impale-extraction Surpassing (11), Fissure Surpassing (10). By keyword: Surpassing
  99 lines, Impale 43, Shock 43, Shades 38, Presence 38, Fissures 31, Aftershock 30, Boosted 28,
  Remnants 27. Also move lines with no calculation meaning out of the census, the way "Grants Skill"
  went: gold and item-quantity lines (8 "increased Quantity of Gold" lines) are the first.
- **G4 (gems), re-scoped:** the 1.0 export renamed or added most gem stats. 868 active and 397 support
  stat names have no calculation, up from 402 / 263; 520 active and 185 support names are new since
  the 8 December census. "43 new Shadow stats" no longer describes the job.
  1. Classify every unmapped stat: `SkillStatNoCalc` (cosmetic, animation, AI, UI) or needs a calculation.
  2. Wire the calculation ones in order of how many gems use them.
  3. Move the gem census into the repo like G0 did (e.g. `OptimizeBuild.py --gemgaps`). It lives in
     `AIProgressFolder/…/gem_census/` with the main-tree path hard-coded.
- **G6 (dead mods):** 331 candidates covering 991 cache lines
  ([census/dead-mods_merged.tsv](build-optimizer/census/dead-mods_merged.tsv); was 322 / 939). 13
  names are new since the merge, among them upstream features the 5.0 fixtures never exercise:
  `GuardFromLifeFlaskRecovery`, `GuardMaximumBasedOnEnergyShield`, `DecayInflicted`,
  `PlayerHasNightguard`, `DodgeRollDistance`, `DodgeRollSpeed`. The runtime census only sees names
  queried while those fixtures run, so first add fixtures that use Guard, Decay and Nightguard.
  Otherwise working upstream code shows up as dead.
- **G7 (items), status after the merge:**
  - Third weapon set: landed in the item UI and calcs (slots "Weapon 1 Set 3" / "Weapon 2 Set 3" in
    CalcSetup, flag `AdditionalWeaponSet` from "Gain an additional Weapon Set"). The optimizer
    handles only the main and swap sets (`BuildOptimizer.lua` weapon slots) and needs set 3.
  - Trap crafting and Hand Wraps arrived with the merge. Verify them in the UI walk (Phase T).
  - Uniques: 443 entries, the same count as before 1.0. Compare against the game's 1.0 unique list and
    add the missing ones with upstream's generator ([updatingUniques.md](updatingUniques.md)); the 5
    unresolved unique mod IDs are in close-out item 3.
- **calcOffenceFixPlan Phase 3 remainder, unblocked:** F1a/F1b (the 1.0 Impale model) and F2
  (Aftershock) waited on U3 = Phase U. Do F1 as the Impale step of G3, then L19 (the defence side of
  F1). **L14 (Nebuloch, D-042):** the data now carries Nebuloch's 1.0 wording ("Damaging Attacks which
  do not already consume Endurance Charges consume an Endurance Charges if able to Critically Hit",
  `Uniques/mace.lua`), so the ruling has to be redone against the new text.

### New phases

- **Phase R — re-run the three optimizer targets on 1.0 data.** The results in
  [buildOptimizerRuns.md](buildOptimizerRuns.md) are pre-1.0: highest DPS Hand of Chayula 193.15M,
  best overall Blood Mage Hexblast, tankiest Titan Earthquake. Re-run after the close-out and after
  every G phase that changes what the optimizer scores; record each run there. Two pool gaps on
  1.0 data:
  - Spellslinger and Cast on Melee Kill are item-granted (`fromItem`) in 1.0, so the gem search
    (which skips `fromItem`) can no longer pick them as meta skills.
  - The third weapon set (G7).
- **Phase T — UI test automation** per [uiTestPlan.md](uiTestPlan.md) (UI0–UI7). After UI2 the
  headless walk becomes a merge gate. First use: walk `build-optimizer` and `upstream/dev` and diff
  the reports. That catches UI regressions from the merge in PassiveTreeView, ConfigOptions, the
  ItemsTab weapon sets and CompareTab. Open decisions are in uiTestPlan.md §5.
- **Phase S — later upstream syncs.** Upstream keeps fixing 1.0 after 0.26.0 (Corrupted Blood is
  unmapped there too; the unique generator is new). For each upstream release:
  - fetch only with the user's OK;
  - merge on a fresh branch;
  - run the same gates: suite, reload-check, census delta with the merge-regression check, ModParser
    duplicate-key scan, proof harness, UI walk.

### Definition of done for "1.0 complete" (proposal; the user decides)

1. Phase U close-out done: suite green, reload-check FAILURES 0 on the new baseline, proof harness
   green, `merge-regressions.tsv` empty.
2. Every 1.0 gem stat is mapped or listed in `SkillStatNoCalc` with a reason: 0 unclassified.
3. Every unreadable template with 3 or more lines is parsed, classified as non-calculation, or has a
   recorded design decision. The long tail below that is listed, not hidden.
4. Dead-mod candidates triaged: a consumer added, or the name allowlisted as built at run time.
5. Each G5 tree mechanic that isn't a modifier (Warband, Weapon Mastery choice, "Grants Skill" nodes,
   keystones) is implemented or decided.
6. Phase R re-run on 1.0 for all three targets, with the third weapon set supported.
7. The Phase T UI walk is green: every view and popup opens, and no Lua error occurs.

### Updated execution order

Phase U close-out (items 1–8) → Phase T UI0–UI2, in parallel with the G4 classification → G2 together
with calcOffence F1/F2 (Impale, Aftershock) → G3 Surpassing → G5 → rest of G3 → G6 → G7. Phase R runs
after each phase that changes what the optimizer scores; Phase S runs per upstream release.

## Agent routing (role / model / effort per open item)

Per `.github/copilot-instructions.md`. Caps: 7 points total (haiku 0.5/1/1.5/2, sonnet 1.5/2/2.5/3, opus 3.5/4/4.5/5 for low/medium/high/xhigh), at most 3 haiku, 2 sonnet, 1 opus at once; each parallel agent in its
own worktree. `planner` = the session model (decisions, verification, merges, gates, pushes). Owner column: **C** = Claude
session, **pi** = the pi agent (its own worktree/branch; it takes G3, G5, G7, calcOffence F1/F2/L19 and Phases R, T, S).

| Item | Increment | Agent | Owner |
|---|---|---|---|
| U-1 | Full suite on the branch head (background, 55–70 min) | `planner` runs; `tester / haiku / low` digests the log | C |
| U-2 | Reviewer probes as specs (Walking Calamity, Toxic Domain, Seething Metal) | `implementer / sonnet / medium` | C |
| U-4 | Reload-check: per-fixture diff review | `tester / haiku / low` digest, `planner` decides, `scribe / haiku / medium` writes the decision entry | C |
| U-4b | Decide the two `0_5` fixtures | `planner` | C |
| U-5 | 5.0 proof harness re-baseline on 1.0 data | `engineer / sonnet / high` | C |
| U-6a | One Guard model | `planner` decides, then `engineer / sonnet / high` | C |
| U-6b | One Monster Power model | `planner` decides, then `implementer / sonnet / medium` | C |
| U-6c, U-6d | Coursing Current Electrocute; Slowing Potency add vs multiply | `implementer / sonnet / medium` | C |
| U-6e | `ActiveMineLimit` 0: does 1.0 have mines | `researcher / sonnet / medium`, then `implementer` | C |
| U-6f | Eclipse / Nightguard assumptions against the game | `researcher / sonnet / medium`, `planner` decides | C |
| U-6g | Elemental Storm overlap cap (`number_of_tornados_allowed` 50) | `engineer / sonnet / high` | C |
| U-6h | Corrupted Cry / Corrupted Blood stat | `researcher / sonnet / medium`, then `engineer` | C |
| U-6i | Restore two-spell meta-skill spec coverage | `implementer / sonnet / medium` | C |
| U-7 | Dead-code cleanup after 1.0 | `engineer / sonnet / high` (gate: suite + reload-check, planner) | C |
| U-8 | Housekeeping removals | `planner`, only with the user's OK | C |
| G2 rest | Remaining unreadable templates (Remnant range, Pin, Ambush, extract-Impale) | `implementer / sonnet / medium` per template family | C |
| G4-2 | Wire the remaining CALC-HIGH gem stats; `--gemgaps`; Rearm map | `implementer / sonnet / medium` (`engineer` for a new consumer) | C |
| G6 | Dead-mod triage: add consumers or allowlist | `engineer / sonnet / high`; census rerun `tester / haiku / low` | C |
| G3 | Mechanic families (Surpassing, Shades, Impale, Boosted, Fragment) | `engineer / sonnet / high`; `planner` logs the model decision | pi |
| G5 | Non-modifier tree mechanics | `planner` decides each, `engineer / sonnet / high` builds | pi |
| G7 | Items: unique generator, third weapon set in the optimizer, trap crafting, Hand Wraps | `engineer / sonnet / high` | pi |
| F1b/F2b/L19 | Impale extraction pairing, show-average Aftershock channel, defence-side Impale | `engineer / sonnet / high` (`opus` override if two attempts fail) | pi |
| R | Optimizer re-runs on 1.0 (three targets, then cluster trap) | `planner` starts; `tester / haiku / low` watches and digests | pi |
| T | UI test driver UI0–UI7 | `engineer / sonnet / high` (UI0–UI2), `implementer / sonnet / medium` (UI3+) | pi |
| S | Upstream sync | `planner` merges, `engineer / sonnet / high` for conflicts, `reviewer / opus / high` for the diff | C |
| Review | Per-phase diff review | `reviewer / opus / high` | C |
| Final | End-of-plan code review | `reviewer / opus 5.5 / xhigh` | C |
| Status | Plan status and `D-nnn` entries after each increment | `scribe / haiku / medium` | owner of the increment |

## Archive convention

Superseded plans move to `docs/archive/` (git mv, history intact) and are never edited again;
this file is the only forward plan. Exception made once, 2026-12-17: "The approximation model"
section was copied out to the live [approximationModel.md](approximationModel.md) because shipped
code cites it as the design of a shipped feature; the archive copy stays untouched. Decision log
entries stay in `phase-decisions.md` — archive notes there may point at `docs/archive/` paths.