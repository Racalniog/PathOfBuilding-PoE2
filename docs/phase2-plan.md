# Plan: Phase 2 — gem-stat wiring (not-done list)

Created 2026-12-08, split out of `phase2-phase3-plan.md` per user direction (one plan per phase,
each listing every point not done yet). The combined plan stays as the historical record,
`calculationGapsPlan.md` as the longer historical record.

**Scope: Phase 2 only (gem-stat wiring).** Excluded by the standing scope direction: optimizer
perf (#5), Phase 4/5/6, the Shadow 1.0 track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-08)

- Branch `build-optimizer`, HEAD `4c1f8c641`, working tree clean, **8 commits ahead of origin —
  local-only, never push without the user**.
- **Phase 2 wiring is CLOSED** (window-16, `03f3a0b30` + docs `4c1f8c641`): the census long tail
  has no clean channel mappings left (windows 13/14/15 adjudications, suffix-analogy sweep
  finished 2026-12-04).
- Census (window-16 logs, `AIProgressFolder/PathOfBuilding-PoE2/window16/`): **384 active /
  259 support** unmapped gem stats — every one belongs to a blocker family below or to the NoCalc
  display-only policy.
- Verification state: full suite **1203 / 0 / 0 / 0** (663.5 s), reload-check **FAILURES 0**
  (bit-identical, 701 + 694 fields), census delta exactly the wired/NoCalc'd stats.

## Not-done items — all blocker families; no clean wiring remains

**Standing decision (windows 13-16): do not drip-feed the blocker families** — semantically wrong
approximations. Analogy builds (D12 addendum 2 policy) are allowed only when the optimizer
objective (`CombinedDPS^(1-w) x TotalEHP^w`) makes the term non-inert by construction:

- built precedent: A4 Caltrops + A5 Briarpatch (config-share term, default 0, ponytail ceiling,
  Phase 6 calibration);
- counter-precedent: A7 Haemocrystals — attempt REVERTED, the anchor is structurally zero
  (the support's `cannot_cause_bleeding` propagates to the supported skill, so a bleeding-anchor
  term collapses to nil/0 the moment the gem is socketed).

### 1. Flask-charge generation event model

Unblocks: Gorge (`support_grants_X_life/mana_flask_charges_on_using_corpse` x2), the
killing-blow flask/charm charge family (BountySupport x3, ManaFlaskSupport x3, CharmBountySupport
x3), and Feast of Flesh per-corpse recovery. Prerequisite for deriving flask uptime instead of the
configured `approxFlaskUptime` share (`calcLib.approxUptime` is the recorded upgrade path once
generation is modelled; flask base data carries duration/charges but no generation rate).

### 2. Charge-gain rate completion

The gain channels exist (`approxCharges`, CalcPerform ~:1058: kill/hit/crit/per-hit/per-kill,
armour-break and heavy-stun with declared-event approximations from D2/D3). Remaining stats need
event rates that do not exist: perfect-timing hits (PerfectEnduranceSupport), combo spend
(AilithLineageSupport), on stun (WingBlast), on block (MagmaBarrier). The spend-timing family
(ChargeRegulation `consume_frenzy_power_and_endurance_charge_every_x_ms`, OilBarrage
`electric_spit_empowered_channel_consume_power_charge_per_X_ms`) needs a spend-timing model.

### 3. Charge-spend → effect conversions

JaggedGroundSupport x2 (consume endurance → create jagged ground — also blocked by the ground
coverage model, Phase 3 item 8), AbidingHex (consume power charge → curse duration), CreepingChill
(consume power charge → trigger on ice crystals — entity family, item 4).

### 4. Entity families (E2)

A6 Toads (spawn flag, no damage channel), A7 Haemocrystals (needs bleed-consumption + explosion +
remaining-bleed tracking across skills; see counter-precedent above), corpse-position /
corpse-probability families (no position model, no consumption loop), splinter / wildshard stack
families (Sione's Temper lineage — Markov-chain expectation with an unsourced cap), verisium
infusion, incinerate fuel, exposure compounding (no honest consumer — window-14).

### 5. Projectile behavioural geometry

Nova projection, direction conditions, stochastic fork/chain/pierce (family closed window-A5).
The count channel is live (Wildshards D13 precedent: expected-count pattern merged onto base
ProjectileCount); geometry needs a hit-distribution model — the engine never models hit
distribution (every additional projectile counts as a full hit).

### 6. Warcry-echo monster power

`support_echoing_cry_warcry_monster_power_+%_final` (EchoingCrySupport): skill-side numeric mods
never reach the player-level WarcryPower read; needs a new propagation model.

### 7. Remnant orb / recovery share

The ward-gain channel is built (window-15, `ffcafe122`); the spawn-orb-on-kill / storage stats are
NoCalc'd pending a recovery-orb event model — the same family as item 1.

### 8. E4 remainder — support → player-defence routing

Steadfast's stun half is wired (D8). The remaining player-defence support stats are blocked on the
buffs→modDB merge decision (touches every defence read; the merge exists for buffs at
CalcPerform:3777; AilmentThreshold deferred on the calcLib.val zero-base).

### 9. One-offs that fail the ladder (D10 cheap-win sweep precedent)

- `recover_%_maximum_mana_on_cull` (ManaOnCullSupport): needs a new stat + consumer + display +
  spec for ONE gem stat — fails rung 1.
- `support_charged_shots_recover_%_mana_cost_on_use`: no cost-refund channel exists.
- Stun-threshold stats whose conditions have no config source (`Condition:PerformingAction` /
  `Condition:RunicFortress`): semantics not adjudicable offline.

### 10. NoCalc inventory — map when the model exists

`SkillStatNoCalc.lua` holds display-only stats (waves 4/6/7 precedent): caltrops x4 (map when a
dodge-rate model exists), briarpatch x4 (ground-patch model), haemocrystals x3, remnants x9
(recovery-orb model = item 1/7). Policy: timing/duration/tuning stats with zero consumers go to
NoCalc; number-changing stat names stay as genuine gaps.

## Standing rules

- Every increment ships the **verify triple**: spec suite green, `reload_check_driver.py`
  bit-identical (FAILURES 0), census delta exactly equals the stats touched.
- An implementation is not done until a minimal optimizer run reaches the wiring path.
- Never NoCalc a stat referenced by a `ponytail` comment.
- Line endings are mixed per file — preserve each file's own endings; assert anchors match
  exactly once.
- Commits stay local; never push without the user.

## Verification tooling (paths)

- Suite runner: `AIProgressFolder/PathOfBuilding-PoE2/window16/full_suite.sh` (sed the window
  number for a new window; ~11 min, writes its own log).
- Reload check: `AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/
  reload_check_driver.py`.
- Census: `AIProgressFolder/PathOfBuilding-PoE2/gem_census/run_active.py` / `run.py`; diff
  stat-name sets before/after per increment.
- Lua syntax check + busted: `AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/run-spec.sh
  <spec>`.