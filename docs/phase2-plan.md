# Plan: Phase 2 — gem-stat wiring (not-done list)

Execution charter: the repo-root `AGENTS.md` (blanket analogy directive, 2026-12-08);
decisions are recorded in `docs/phase-decisions.md`.

Created 2026-12-08, split out of `phase2-phase3-plan.md` per user direction (one plan per phase,
each listing every point not done yet). The combined plan stays as the historical record,
`calculationGapsPlan.md` as the longer historical record.

**Scope: Phase 2 only (gem-stat wiring).** Excluded by the standing scope direction: optimizer
perf (#5), Phase 4/5/6, the Shadow 1.0 track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-08)

- Branch `build-optimizer`, HEAD `dd9dd5a4d` (item-12 increment; + docs fixup), working tree
  clean, **13 commits ahead of origin — local-only, never push without the user**.
- **Phase 2 wiring is CLOSED** (window-16, `03f3a0b30` + docs `4c1f8c641`): the census long tail
  has no clean channel mappings left (windows 13/14/15 adjudications, suffix-analogy sweep
  finished 2026-12-04).
- Census (window-16 logs, `AIProgressFolder/PathOfBuilding-PoE2/window16/`): **384 active /
  259 support** unmapped gem stats — every one belongs to a blocker family below or to the NoCalc
  display-only policy.
- **Item-12 increment (2026-12-08, D-003):** the 4 unadjudicated census stats are resolved —
  3 glory-conversion stats wired, `base_debuff_slow_magnitude_+%` blocked (no consumer). Census
  is now **382 active / 258 support** (`gem_census/census_{active,support}_item12.log`); delta
  exactly the wired stats, no regressions.
- Verification state (item-12 increment, 2026-12-08): full suite **1206 / 0 / 0 / 0** (+3 =
  TestGloryGeneration), reload-check **FAILURES 0** (bit-identical, 701 + 694 fields), census
  delta exactly the wired/NoCalc'd stats, minimal optimizer run clean.

## Not-done items — all blocker families; no clean wiring remains

**Execution policy (superseded 2026-12-08 by the blanket analogy directive, D-001 / charter
`AGENTS.md`):** every design decision these families need is made by the agent on the spot,
documented in `docs/phase-decisions.md` the same day, and the build proceeds on it — there is no
user-decision gate. The windows 13-16 "do not drip-feed" restriction predates the directive and
is superseded; what survives is a build-quality criterion, not an authority gate: an analogy
build is worth landing when the optimizer objective (`CombinedDPS^(1-w) x TotalEHP^w`) makes the
term non-inert by construction, and a structurally-zero or semantically-wrong build is reverted,
documented, and the next increment continues (the charter revert rule):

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

### 11. Generic tail families — documented blockers, enumerated for completeness (audit 2026-12-08)

The window-13 closure and the C2 family adjudication (`calculationGapsPlan.md`) cover the census
remainder beyond the named families above: "stats with no engine channel, plus the timing /
knockback / ward-recovery / skill-limit families — each a documented model blocker, not a wiring
shortcut." Counts are approximate (families overlap); representative stats from the window-16
census logs:

- **Timing / lockout / duration tuning** (≈40): `animation_cancelling_lockout_time_+%`,
  `skill_do_not_elapse_channel_time_while_barraging`,
  `channel_start_lock_cancelling_scales_with_attack_speed` — no timing model; NoCalc candidates
  under item 10 when zero-consumer.
- **Knockback** (≈13): `base_knockback_distance`, `generic_knockback_+%_final_at_{max,min}_distance`,
  `knockback_distance_+%_final_vs_unique_enemies`, `cannot_knockback`,
  `skill_cannot_be_knocked_back`, `leap_slam_always_knockback_within_range`. The KnockbackChance /
  KnockbackImmune consumers exist (CalcOffence:5711-5716, CalcDefence:2087), but the gem-side
  distance/immunity variants have no scored consumer — inert-wiring discipline applies.
- **Ward/life-spend conversions** (≈8): `skill_eternal_march_life_per_ward_spent_%`,
  `support_healing_runes_healing_per_ward_spent_%`, `animus_exchange_spend_up_to_X_life` — no
  resource-spend tracking model.
- **Skill-limit / usage / reload / stack caps** (≈8): `conditional_skill_additional_usages_after_
  meeting_requirement`, `active_skill_cannot_manually_reload`,
  `crossbow_ammo_skill_has_passive_reloading`, `ghost_dance_max_stacks`,
  `skill_can_add_multiple_charges_per_action`, the `overcharged_spear_*` family — no usage-count /
  ammo model.
- **Targeting / range / geometry parameters** (≈60, largest tail): `magma_orb_*_distance/impact/
  target_*`, `bone_spear_target_rectangle_length`, `disengage_cone_radius`,
  `primal_strikes_stag_volley_spacing`, `skill_desired_amount_override`,
  `blazing_cluster_subsequent_targeting_radius` — no enemy-position/formation model (E3).
- **Cannot / immunity / reflection flags** (≈24): `skill_cannot_be_frozen/electrocuted/knocked_back`,
  `cannot_be_empowered_by_warcries`, `curses_reflected_to_self`, `shocks_reflected_to_self`,
  `cannot_miss_against_full_life_enemies`, `cannot_consume_impale` (impale is legacy PoE1,
  hard-zeroed at CalcOffence ~:5107). Flag channels exist only partially; the enemy-state ones
  need the E3 enemy model.
- **Meta / enabler stats** (≈6): `skill_can_see_monster_categories`, `base_skill_is_instant`,
  `active_skill_enable_movement_cancelling`, `skill_using_no_fear`,
  `monster_no_life_es_scaling_from_rarity` — display/metadata; NoCalc candidates under item 10.
- **One-off entity/spawn mechanics** (≈30, the remainder of item 4): blood_hunt blood-loss
  consume/explode family, frost_darts mortars, hatching elementals (+radius/death counts),
  ballista ice chunks on killing a frozen enemy, bone shrapnel on killing a pinned enemy,
  volatility detonation (no Volatility model — `skill_conditional_requires_X_volatility`,
  CatharsisSupport, intentionally stays dead), battershout / rune-forged-blades armour-break
  consumption, spectral arrows, Vaal-lineage detonate-on-landing, ice-chunk refire overshoot —
  each needs the E2 entity shape.
- `main_hand_weapon_range_+` — known-inert implementation, do not re-explore (C2).

### 12. Unadjudicated candidates — cheap-win check (audit 2026-12-08; ADJUDICATED 2026-12-08, D-003)

Found while auditing the plan against the census; resolved by the item-12 sweep:

- **Glory conversion stats (3): WIRED (2026-12-08).** All three passed the ladder by reusing
  existing channels — no new event model needed:
  - `active_skill_generates_mp_%_glory_per_heavy_stun` (HammerOfTheGods) re-wired off
    `HeavyStunBuildupAvg` — the declared-event approximation the Enduring Impact charges already use
    (CalcPerform approxRates). The `3daad5a19` un-wire reason ("no HeavyStunChance output exists")
    was stale: the offence now exposes the stun-buildup share (CalcOffence ~:5761).
  - `active_skill_generates_%_of_ward_spent_as_glory` (Skyfall) and
    `active_skill_generates_%_of_life_spent_as_glory` (Zerphi's Infamy support) share one
    `calcs.resourceSpentGlory` pool table (CalcTriggers.lua) over the exact per-second cost rates
    `output.WardPerSecondCost` / `output.LifePerSecondCost` (CalcOffence cost machinery) — no event
    approximation. These are NOT the item-11 "ward/life-spend conversion" blocker family: that family
    is recovery-per-spend tracking with no spend model; these consume cost rates the engine already
    computes. (Life spends reach the rate via mana-cost-to-life-cost conversion mods, e.g. the
    "Skill Mana Costs Converted to Life Costs" jewel/rune mod.)
  - Two latent bugs found and fixed while tracing: (1) Lua precedence — `not (X or 0) > 0` compares
    a boolean with a number, in BOTH glory guards since `0615c4cdc`; the engine's PCall swallows the
    error and leaves a stale env, silently killing the whole SpearOfSolaris/AncestralCry/
    HammerOfTheGods glory path. (2) The glory computation ran in `doActorMisc` (performPass step 7)
    before the offence outputs it reads exist (step 8) — moved to the end of the pass, after
    `calcs.offence` (CalcPerform.lua). Display-only (`Glory/s`, BuildDisplayStats:252) — inert for
    the optimizer objective by construction.
  - Spec: `spec/System/TestGloryGeneration_spec.lua` (3 tests: HotG Heavy Stun, Skyfall Ward,
    Zerphi Life). Census delta: active 384→382 (ward + heavy-stun), support 259→258 (life).
- **`base_debuff_slow_magnitude_+%`: BLOCKED — no consumer.** The stat belongs to Slow Potency
  Support (`sup_dex.lua:5262`, "causing inflicted Slows to be more powerful"; the plan's earlier
  "WhirlingSlash" attribution was wrong — WhirlingSlash carries its own unmapped
  `active_skill_base_slow_debuff_movement_speed_+%_final` instead). The engine models only
  player-side "Slow on You" (`SlowPotency` INC consumed at CalcDefence:2028 / CalcPerform:1453);
  there is no model of enemy-slow inflicted by the player — `base_debuff_slow_magnitude_+%` has no
  SkillStatMap entry and no scored consumer, so inert-wiring discipline applies. Number-changing
  stat, so it stays a genuine gap (item-10 policy), not NoCalc.

With these, the item-12 sweep is closed: every census stat is now either mapped, NoCalc'd, or
belongs to a blocker family above.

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