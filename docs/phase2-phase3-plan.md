# Plan: Phase 2 + Phase 3 remainder (scoped 2026-12-08, window-15)

Supersedes the "Remaining tasks" sections of `calculationGapsPlan.md` for planning purposes; that
document stays as the historical record. **Scope: Phase 2 (gem-stat wiring) and Phase 3 (missing
mechanics) only.** Excluded by user direction: optimizer perf (#5), Phase 4/5/6, the Shadow 1.0
track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-08)

- Branch `build-optimizer`, HEAD `ffcafe122` (window-15: Ward-per-Remnant channel + 9 remnant
  NoCalc stats), working tree clean, **5 commits ahead of origin — local-only, never push without
  the user**.
- Census (window-15 logs, `AIProgressFolder/PathOfBuilding-PoE2/window15/`): **388 active /
  259 support** unmapped gem stats.
- Verification state: full suite **1192 / 0 / 0 / 0** (665.6 s), reload-check **FAILURES 0**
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

### 2.1 Buildable now — charge-requirement gates (5 stats)

`active_skill_requires_X_endurance_charges` (AncestralWarriorTotem),
`active_skill_requires_X_frenzy_charges` (WindSerpentsFury x2),
`active_skill_requires_X_power_charges` (ChargedStaff),
`active_skill_requires_X_power_or_endurance_charges` (MetaSpellTotem).

Direct precedent: the `RequiredComboStacks` gate (`CalcActiveSkill.lua:~940`) — map the stat to a
new BASE channel, and when the skill's charge view is below the requirement, disable the skill with
a "Requires N <type> Charges to use" reason. Charge counts are readable from the config
(`ConfigOptions.lua:910-926`: `PowerCharges`/`FrenzyCharges`/`EnduranceCharges` OVERRIDE mods) and
the approxCharges estimate; exact channel choice (OVERRIDE vs estimated count, and which view a
gate reads) is the one implementation detail to settle in-window. `power_or_endurance` needs the
either-or form (either count suffices).

Ponytail class: the gate reads the configured/estimated count, not a charge-economy simulation —
same ceiling as the combo gate; upgrade path = the charge acquisition model.

`skill_conditional_requires_X_volatility` (CatharsisSupport) stays dead: Volatility has no model
(documented in the Phase 3 minion item).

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
- **Leech and flask overflow** — leech is modelled at the engine's rate; "overflow" has no
  consumer identified.
- **"Sacrifice N% of maximum Life to gain that much Energy Shield when you Cast a Spell"** (item
  line, ModItemExclusive) — known sibling misparse (parses as SkillName "Sacrifice" + Life BASE);
  a per-cast sacrifice-for-ES event channel is new architecture. Do not partially wire.
- **Offering entity survivability** — dead end (offerings are buffs, never entities); do not
  re-explore.

## Suggested window order

1. **Window-16: charge-requirement gates** (§2.1) — the only clean wiring left in the census;
   one increment, spec + triple, ~small.
2. **Window-17+: pick from the design-decision list** above, or stop Phase 2/3 wiring entirely and
   treat the documented blockers as the closing state. There is no remaining batch of cheap wins;
   per the windows 13-15 conclusions, drip-feeding the blocker families produces semantically
   wrong approximations.

## Verification tooling (paths)

- Suite runner: `AIProgressFolder/PathOfBuilding-PoE2/window15/full_suite.sh` (sed the window
  number for a new window; ~11 min, writes its own log).
- Reload check: `AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/
  reload_check_driver.py`.
- Census: `AIProgressFolder/PathOfBuilding-PoE2/gem_census/run_active.py` / `run.py` (logs to
  `window15/census_*_window15.log`); diff stat-name sets before/after per increment.
- Lua syntax check + busted: `AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/
  run-spec.sh <spec>`.