# Plan: Phase 2 + Phase 3 remainder (scoped 2026-12-08, updated window-16)

> **Superseded 2026-12-17** by the 1.0-era re-measure in
> [calculationGapsPlan.md](calculationGapsPlan.md#re-measure-and-forward-plan-10-era-2026-12-17).
> The 1.0 tree and the upstream 1.0 export reopened Phase 2/3. Several blocker families below
> (Gorge flask charges, Greatwood, remnant chance, heavy-stun/perfect-timing charges) were wired after window 16.

**Split 2026-12-08 per user direction:** the authoritative not-done lists now live in
`phase2-plan.md` (gem-stat wiring) and `phase3-plan.md` (missing mechanics), each reconciled
against the code. This document stays as the historical record; where it disagrees with the split
plans, the split plans win (one known stale entry corrected below).

Supersedes the "Remaining tasks" sections of `calculationGapsPlan.md` for planning purposes; that
document stays as the historical record. **Scope: Phase 2 (gem-stat wiring) and Phase 3 (missing
mechanics) only.** Excluded by user direction: optimizer perf (#5), Phase 4/5/6, the Shadow 1.0
track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-08)

- Branch `build-optimizer`, HEAD `03f3a0b30` (window-16: charge-requirement gates), working tree
  clean, **8 commits ahead of origin — local-only, never push without the user**.
- Census (window-16 logs, `AIProgressFolder/PathOfBuilding-PoE2/window16/`): **384 active /
  259 support** unmapped gem stats.
- Verification state: full suite **1203 / 0 / 0 / 0** (663.5 s), reload-check **FAILURES 0**
  (bit-identical, 701 + 694 fields), census delta exactly the wired/NoCalc'd stats.
- Deferred gem families fully adjudicated: A4 Caltrops + A5 Briarpatch BUILT (config-share
  approximation, Phase 6 marked); A8 Remnants ward channel BUILT (window-15); A6 Toads, A7
  Haemocrystals, warcry-echo monster power = model blockers (documented, do not re-explore).

## Standing rules (unchanged)

- Every increment ships with the **verify triple**: spec suite green, `reload_check_driver.py`
  bit-identical (FAILURES 0), census delta exactly equals the stats touched.
- Line endings are mixed per file (SkillStatMap/CalcOffence/SkillStatNoCalc CRLF, CalcSections LF,
  specs LF): preserve each file's own endings; assert anchors match exactly once.
- Commits stay local. Never push.
- Never NoCalc a stat referenced by a `ponytail` comment (standing user decision).
- An implementation is not done until a minimal optimizer run reaches the wiring path (standing
  rule); probes alone don't count.

## Phase 2 — gem-stat wiring: what actually remains

The census long tail is **exhausted for clean channel mapping** (windows 13/14/15 adjudications,
suffix-analogy sweep finished 2026-12-04). What is left splits three ways:

### 2.1 BUILT (window-16, `03f3a0b30`) — charge-requirement gates (5 stats)

`active_skill_requires_X_endurance_charges` (AncestralWarriorTotem),
`active_skill_requires_X_frenzy_charges` (WindSerpentsFury x2),
`active_skill_requires_X_power_charges` (ChargedStaff),
`active_skill_requires_X_power_or_endurance_charges` (MetaSpellTotem) — all four mapped in
SkillStatMap next to the combo entries; the gate sits in CalcActiveSkill right after the combo
gate (same precedent), 11-test spec `TestChargeRequirementGates_spec.lua`. Settled details:

- **Count source**: the configured count — the ConfigOptions "Do you use ... Charges?" check plus
  the "# of ... Charges" OVERRIDE, else the base maximum (`<Charge>ChargesMax`). Not the
  approxCharges estimate: an unmodeled charge type is unknown at setup time, never zero, and never
  gates (gating on it would silently disable skills the build can use in game).
- **Either-or form** (`power_or_endurance`): disables only when both modeled types are short.
- **ConfigTab quirk inherited**: a "# of ... Charges" override of 0 is skipped (count-type vars
  treat 0 as unset), so the minimum modeled count is 1 — a required-1 skill is never disabled
  through the channel. Pre-existing ConfigTab behavior, same class as combo stacks.
- **Spell Totem meta routing**: meta container gems generate no player skill, so the requirement
  is read from the meta skill's own mod list in `displaySkillList` (verified end-to-end); whether
  that disable flag routes to the totem's in-game usage is a meta-gem modeling concern outside
  this gate.

Ponytail class (ceiling unchanged): the gate reads the configured count, not a charge-economy
simulation — same class as the combo gate; upgrade path = the charge acquisition model.

`skill_conditional_requires_X_volatility` (CatharsisSupport) stays dead: Volatility has no model
(documented in the Phase 3 minion item).

**With §2.1 built, the census long tail has no clean channel mappings left** — Phase 2 wiring is
closed; what remains is the §2.2 blocker families (need mechanic models the engine lacks) and the
§2.3 NoCalc display-only policy.

### 2.2 Documented blockers — do not re-explore without a design decision

Each needs a mechanic model the engine lacks; upgrade paths recorded in
`calculationGapsPlan.md` §2/§3 and the window logs:

- **Flask-charge generation event model** — unblocks Gorge (`support_grants_X_life/mana_flask_
  charges_on_using_corpse`) and Feast of Flesh per-corpse recovery; prerequisite for deriving
  flask uptime instead of the configured `approxFlaskUptime` share.
- **Charge-gain event channels** (armour break, heavy stun, perfect timing, combo spend) — the
  bonus channels (`AdditionalChargeChance`, `ChargeNotRemovedChance`) have consumers since
  window-A2, but gem-only gain stays 0 without these rates. E1-era windows D1-D5 covered the
  merged-view reads; the gain-side rate model is the remaining piece.
- **A8 Remnants orb/recovery share** — the ward-gain channel is built; the spawn-orb-on-kill /
  storage stats are NoCalc'd pending a recovery-orb event model (same family as the flask-charge
  model above).
- **Projectile behavioural models** (nova projection, direction condition, stochastic fork/chain/
  pierce) — family closed window-A5; needs new channels + models, not mappings.
- **Corpse-position / corpse-probability families** — dead (no position model; no consumption loop
  to scale).
- **Warcry-echo monster power** — dead: skill-side numeric mods never reach the player-level
  WarcryPower read; needs a new propagation model.
- **Exposure compounding, Incinerate fuel, Verisium infusion** — no honest consumer (window-14).

### 2.3 NoCalc display-only policy

Timing/duration/tuning stats with zero calc consumers go to `SkillStatNoCalc.lua` (waves 4/6/7
precedent; window-15 remnant wave = 9 stats). Number-changing stat names stay as genuine gaps.

## Phase 3 — missing mechanics: what actually remains

Items 1 (Infusion/Archon), 2 (Charges), 4 (Ailments), 6 (Thorns/ground/overkill/Presence),
7 (Minions/companions/totems) are **done** with specs. Items 3 (recovery in the survivability
score) and 5 (guard/block/stun/parry) were residual-checked in the window-14 addendum: **no
buildable wiring gap remains** — the remainders are Phase 6 calibration (out of scope) or event
models that do not exist (blockers, listed above).

Open items are all **design decisions**, not incremental wiring:

- **Mirage Archer / Projected Mirage** — closed window-11 respecting the upstream disable
  (`CalcPerform.lua:4157`). Revisit only when upstream re-enables or the user approves; then full
  suite + reload check + output-diff review before believing any number. 1.0 data note: renamed
  Projected Mirage, Reservation Efficiency 40%→20%.
- **Ballista totem-damage model** — placement/limit channels exist, bolt damage does not; needs a
  totem-actor damage pipeline (new architecture). Documented, not implemented.
- **Elemental Sundering consume** — no calc consumer anywhere; needs an "ailments on nearby
  enemies" count + explosion mechanic. Do not partially wire.
- ~~**Leech and flask overflow**~~ — **STALE, corrected 2026-12-08: DONE (window 10, A10).** The
  five overflow lines parse to flags (`ModParser.lua:2589-2596`) and `BuildOptimizer.lua:314-315`
  scores headroom via the `approxOverflowRecovery` config share gated on a life/ward flag (mana
  parsed, not scored; whole-pool-share guess ponytail'd, Phase 6). See `phase3-plan.md`.
- **"Sacrifice N% of maximum Life to gain that much Energy Shield when you Cast a Spell"** (item
  line, ModItemExclusive) — known sibling misparse (parses as SkillName "Sacrifice" + Life BASE);
  a per-cast sacrifice-for-ES event channel is new architecture. Do not partially wire.
- **Offering entity survivability** — dead end (offerings are buffs, never entities); do not
  re-explore.

## Suggested window order

1. ~~Window-16: charge-requirement gates (§2.1)~~ — **DONE** (`03f3a0b30`).
2. **Window-17+: there is no remaining clean wiring.** Either pick a design decision from the
   Phase 3 list above (each is new architecture or an upstream re-enable), or stop Phase 2/3
   wiring entirely and treat the documented blockers as the closing state. Per the windows 13-16
   conclusions, drip-feeding the blocker families produces semantically wrong approximations.

## Verification tooling (paths)

- Suite runner: `AIProgressFolder/PathOfBuilding-PoE2/window16/full_suite.sh` (sed the window
  number for a new window; ~11 min, writes its own log).
- Reload check: `AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/
  reload_check_driver.py`.
- Census: `AIProgressFolder/PathOfBuilding-PoE2/gem_census/run_active.py` / `run.py` (logs to
  `window16/census_*_window16.log`); diff stat-name sets before/after per increment.
- Lua syntax check + busted: `AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/
  run-spec.sh <spec>`.