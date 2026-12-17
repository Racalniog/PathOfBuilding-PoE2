# Forward plan — optimizer fixes, upstream 1.0 sync, gap phases

**Written 2026-12-17.** Branch `build-optimizer` @ `5728abfa8` (+ docs). Upstream reference:
`upstream/dev` @ `3d6df1a66` (release 0.26.0), 127 commits ahead of merge base `97b8e1d34`.

This is the single forward plan. It supersedes and replaces, with the full text preserved in
[archive/](archive/):

| Archived | Was |
|---|---|
| [buildOptimizerReviewPlan.md](archive/buildOptimizerReviewPlan.md) | increment log 1.1–6.1 + the 2026-12-17 review findings (full traces) |
| [calculationGapsPlan.md](archive/calculationGapsPlan.md) | the Nov/1.0 censuses + G0–G7 full text |
| [phase2-phase3-plan.md](archive/phase2-phase3-plan.md), [phase2-plan.md](archive/phase2-plan.md), [phase3-plan.md](archive/phase3-plan.md) | pre-1.0 phase plans |

Still live beside this plan: [phase-decisions.md](phase-decisions.md) (decision log D-001…D-066),
[calcOffenceFixPlan.md](calcOffenceFixPlan.md) (open items: L14 Nebuloch ruling D-042, L19 blocked on
F1 D-043, U3/G5 upstream sync), and the reference docs
([buildOptimizer.md](buildOptimizer.md), [buildOptimizerRuns.md](buildOptimizerRuns.md),
[calcOffence.md](calcOffence.md), [addingSkills.md](addingSkills.md), [addingMods.md](addingMods.md),
[modSyntax.md](modSyntax.md), [rundown.md](rundown.md), [speedrunDps.md](speedrunDps.md)).

**Standing goal (directive, 2026-12-07):** every window moves at least one of the three optimizer targets —
highest-DPS build, overall best build (score with survivability weight), tankiest build. The census
numbers below justify the order: the engine cannot score what it cannot read, and the biggest reader
of 1.0 wording is upstream.

---

## Phase F — fix the review findings (before anything else)

The 2026-12-17 independent review of Inc 5.2a–d + D-066 found nine defects; findings 1–3 were
re-checked against the code, 4–8 rest on the reviewer's probes (trace before patching). Full traces:
[archive/buildOptimizerReviewPlan.md](archive/buildOptimizerReviewPlan.md) (search "Post-landing review").

**Process rules for the increment (agreed 2026-12-17):**
- Every spec must **fail on today's code first** (red-then-green). The reviewer's probe specs are the
  vehicles. A spec that passes before the fix is not a check. Exception: finding 7 folds into the
  existing 5.2a spec as an assertion, no separate spec.
- Targeted spec after each fix; **gate once per increment** at the end (targeted specs, harness,
  reload per-fix, full suite, proof harness) — not per fix.
- Fix order is coupled-pair order: F2 → F3 → F1+F5 → F4 → F6 → F7 → F8.

| # | Finding (one line) | Fix | Spec vehicle |
|---|---|---|---|
| F2 | D-066 slot-type substitution (`CalcActiveSkill.lua:370`) applies to every weapon without a weapon table — caster staves (17 of 48 staff bases aren't Warstaff), wands, sceptres — so a caster staff now satisfies Quarterstaff-only skills (Falling Thunder + Ashen Staff enabled). | Restrict the substitution to `TrapTool`. Upstream can't settle this (fork-only TrapTool model — see Phase U); it stands on its own reasoning. | Caster staff fails a Quarterstaff skill; trap tool still passes. |
| F3 | Off-hand disable narrowed to `DualWieldOnly` for all skills (D-066); Viper Strike + Kris Knife + Shortsword now enabled main-hand-only. Upstream `3d6df1a66` still uses `(DualWieldOnly or weapon2Info)` (`CalcActiveSkill.lua:581`) — settled, no fetch needed for the decision (fetch anyway as a cheap check). | Revert to the pre-D-066 rule; pin the intended behaviour. | Viper Strike + Kris Knife + Shortsword is disabled again. |
| F1+F5 | Off hand lost when a 2H unique (or bow) is tried in Weapon 1: `PopulateSlots` clears the invalid off hand before `savedOff = unequip(...)` (`BuildOptimizer.lua:2346`) → nil saved, never restored, monotonicity broken; bows lose a valid quiver. | One diff: read `equippedItem(ctx, "Weapon 2")` **before** equipping the anchor; decide with `IsItemValidForSlot`, not `tags.twohand`. | 2H-unique anchor keeps the off hand; bow anchor keeps the quiver. |
| F4 | Weapon-2 partner cache filled under the original main hand → a 2H anchor + shield pair can be scored (`CalcSetup.lua:1299` only drops the off hand for `repSlotName == "Weapon 1"`); on commit the shield is dropped. | Skip partners that fail `IsItemValidForSlot` under the anchor. | 2H anchor + shield never scored. |
| F6 | Swap set commits its best pair even at score ≤ `startScore` (`BuildOptimizer.lua:2219` via `:3687`); old code required `better(score, cur)` — this is the "bare Aegis Quarterstaff" mechanism from D-066. | Strict-gain gate for the swap caller. | Swap pair commits only on strict gain. |
| F7 | When `bestMain` is a unique it appears twice in `candidates` (`:2186-2192`), wasting a `weaponCombos` slot. | Skip it in `topUniques`. | Assertion inside the 5.2a spec. |
| F8 | Round-2 meta removal/replace scores before `group.includeInFullDPS = true` (`:4570-4613`) — can accept a removal that lowers group Full DPS. Round-2 meta never runs in any spec (both meta specs use `rounds = 1`). | Set the flag before `cur = eval(ctx)`. | New spec with `rounds ≥ 2` exercising the Round-2 path. |

Finding 9 (test gap) is covered by the specs above: no defect class stays unasserted after F lands.

**Gate artifacts:** targeted specs green → harness 5/0/0/0 → reload per-fix rc=0 → full suite
1375/0/0/0 → proof harness `newScore >= baseline` across 5.0 fixtures. Commit as one grouped
increment (docs included), LF-normalised per the 12-15 lesson.

## Phase U — upstream 1.0 sync (G1; merge strategy is a user decision)

**Prep before the merge (order matters — the mirror loses its wiring if dropped too early):**

1. **Move fork-only wiring out of generated skill files into `Export/Skills` templates.** The fork
   edited `sup_dex/int/str.lua` by 15/22/23 lines against only 13 template lines; any per-gem
   `statMap` living only in `Data/Skills/*.lua` vanishes on the next export. Known wirings to move:
   D-066 weaponTypes, D-030 Eclipse cycle (Darkness), D-031 Cluster Trap cooldown.
2. **Trap data-model decision (new, 2026-12-17).** Upstream 1.0 has `src/Data/Bases/traptool.lua`
   but with a different model: `type = "Trap"`, a full `weapon = {...}` table, `twohand` tags
   ("Basket Trap", "Clay Trap"). The fork's file is `type = "TrapTool"`, no weapon table, D-027
   ExileData names ("Mechanised Trap"). Decide which model wins. If upstream's weapon-table bases
   land, the unarmed-fallback gap disappears and F2's slotItem fix (and possibly the D-066
   TrapTool weaponTypes entries) may evaporate or need rework. **This belongs on the G1 conflict
   list.**
3. **Check whether upstream's exporter emits `weaponTypes`.** If it does, part of D-066 just
   disappears — don't re-merge it by hand.

**Merge:**

- Fresh branch cut from HEAD **after Phase F lands**. Do **not** reuse `sync-upstream-2026-12-14`:
  it sits at `e501b5d6d` (D-035 docs), 64 commits behind HEAD, and buys nothing over a fresh cut.
- Merge `upstream/dev` (recommended over cherry-picking 127 commits — same data conflict at the end,
  more work). Known conflicts: `CalcOffence` / `CalcPerform` / `CalcDefence` / `ModParser` (fork
  +1,101/+1,226/+192/+416 vs upstream +863/+354/+81/+335); `shadow_1_0.lua` (4,737-line mirror vs
  the 1.0 gem export — **drop the file only after step 1 moved its wiring**; Darkness→Nightguard
  rename `842083ca7` touches D-030; Guard model vs our UseApproximations-gated MAX model; upstream's
  third weapon set `6d9679822` vs the swap-set logic; the trap bases from prep step 2).
- **Verify:** the triple (full suite green, `reload_check_driver.py` FAILURES 0, census delta equal
  to exactly what was touched) + the 5.0 proof harness + a fresh census. Expected: upstream closes
  215 of the fork's 1,367 unreadable lines; residual ≈ 1,344 line instances / 821 distinct
  templates on the larger 1.0 data set.

**User decision points:** merge vs cherry-pick (rec: merge); trap-model winner (prep step 2);
shadow_1_0 disposition after the template move.

## Phase G — gap work after the sync

Full census, tables and per-phase detail:
[archive/calculationGapsPlan.md § Re-measure and forward plan](archive/calculationGapsPlan.md#re-measure-and-forward-plan-10-era-2026-12-17).
Order (from the archived plan, unchanged):

| Phase | What | Size / first step |
|---|---|---|
| G0 | Census tooling: skip non-modifier tree lines, report distinct templates, dead-mod census via ModStore query recording | small, do first |
| G2 | Parser pass on 1.0 wording, ranked by template frequency | ~821 templates post-G1; Surpassing/Slow Magnitude/Ambush/Impale-magnitude top the list |
| G3 | 1.0 mechanic families (engine work) | Surpassing chance first (99 lines: `floor(c/100) + frac(c/100)` shared rule), then Shades, Impale, Boosted, Fragment/Detonation |
| G4 | Gems after the 1.0 export: rerun both censuses with NoCalc applied; wire the clear Shadow-stat candidates (contingency trap limit, infinite poison stacks, impale-on-hit, ambush chains, dual-wield projectiles) | 43 new Shadow stats |
| G5 | Tree mechanics that aren't modifiers: Warband choice, Weapon Mastery selection, 26 "Grants Skill" nodes, 12–16 unreadable keystones | design decisions each |
| G6 | Dead mods (parse but nothing reads) + misparse sweep on the 1.0 cache | ~182 candidate names, none confirmed |
| G7 | Items beyond affixes: 1.0 uniques once upstream's generator lands, third weapon set, trap crafting, Hand Wraps | rides on G1 |

## Archive convention

Superseded plans move to `docs/archive/` (git mv, history intact) and are never edited again;
this file is the only forward plan. Decision log entries stay in `phase-decisions.md` — archive
notes there may point at `docs/archive/` paths.