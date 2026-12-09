# Plan: Phase 2 — gem-stat wiring (not-done list)

Execution charter: the repo-root `AGENTS.md` (blanket analogy directive, 2026-12-08);
decisions are recorded in `docs/phase-decisions.md`.

Created 2026-12-08, split out of `phase2-phase3-plan.md` per user direction (one plan per phase,
each listing every point not done yet). The combined plan stays as the historical record,
`calculationGapsPlan.md` as the longer historical record.

**Scope: Phase 2 only (gem-stat wiring).** Excluded by the standing scope direction: optimizer
perf (#5), Phase 4/5/6, the Shadow 1.0 track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-09)

- Branch `build-optimizer`, HEAD `9f8ac88cd` (D-014 increment 15), working tree clean,
  **49 commits ahead of origin — local-only, never push without the user**.
- **D-014 increments 1-10 shipped code** (2026-12-08): armour-break uptime
  (`approxArmourBreakUptime`), on-block/on-stun charges, remnant-orb ward/life/mana recovery
  (`ApproxRemnantPickupShare`), combo-spent + perfect-timing charge gain, Kalguur aux
  reachability, Enduring-Impact unique-enemy charges, corpse lifecycle, Gorge corpse→flask-charge
  (`699d84beb`), Cirel's per-totem. Increments 11-15 were surveys/tail triage (no new code).
- **Window-18 directive (user, 2026-12-09): nothing is ever blocked.** Every missing family
  below gets implemented as a GUI-tagged approximation per the D-014 charter — master
  `useApproximations` toggle + per-mechanic `Approx*` options with guessed defaults + `ponytail:`
  upgrade paths. The "blocked / CLOSED / dead end / do not build / inert-wiring discipline"
  wording still present in item bodies below is historical and is **superseded**; it describes
  what the engine lacked at the time, not a reason to skip. Implement, tag, document, move on.
- Census (D-014 inc-15 logs): **380 active / 249 support** unmapped gem stats.
- Verification state (D-014 inc-12 baseline, code unchanged since): full suite **1233 / 0 / 0 / 0**,
  reload-check **FAILURES 0** (bit-identical, 701 + 694 fields), minimal optimizer run clean.

## Not-done items — window-18 implementation backlog

**Execution policy (D-014 charter, 2026-12-08; reaffirmed window-18, user 2026-12-09):** every
design decision is made by the agent on the spot, documented in `docs/phase-decisions.md` the
same day, and the build proceeds on it. There is no user-decision gate and **no blocked status**:
missing event models, entity lifecycles, geometry and reachability are all implemented as
approximations tagged in the GUI (`useApproximations` + `Approx*` options, guessed defaults marked
for Phase 6 calibration). Terms whose consumer is display-only or structurally zero are still
implemented and tagged — their value is completeness and future reachability, not score. The
older "revert structurally-zero builds" rule applied to attempts that produced a wrong number;
it does not apply to tagged approximations, which are correct-by-construction within their
calibration window.

- built precedent: A4 Caltrops + A5 Briarpatch (config-share term, default 0, ponytail ceiling,
  Phase 6 calibration); D-014 increments 1-10 (the same pattern at scale);
- note: A7 Haemocrystals' bleeding anchor collapses to nil/0 when socketed (`cannot_cause_bleeding`
  propagates to the supported skill) — under the charter it still gets a tagged approximation
  (the anchor is a config share, not the bleed itself).

### 1. Flask-charge generation event model — WINDOW-18 KEYSTONE (inc 18.1/18.2/18.3)

Unblocks: Gorge (`support_grants_X_life/mana_flask_charges_on_using_corpse` x2, generation side
built in D-014 inc 9), the killing-blow flask/charm charge family (BountySupport x3,
ManaFlaskSupport x3, CharmBountySupport x3), and Feast of Flesh per-corpse recovery.
**inc 18.1 (keystone):** derive flask uptime from charge generation in `recoveryRate`
(BuildOptimizer.lua) — per-flask share = min(1, gen x duration / chargesUsed) when
`UseApproximations` and generation > 0, else the configured flat `approxFlaskUptime` share; this
is the recorded upgrade path (`calcLib.approxUptime`) and makes the Gorge term score.
**inc 18.2:** killing-blow base grant + INC channels feeding the keystone. **inc 18.3:** Feast of
Flesh corpse→recovery on the corpse-consume machinery.

### 2. Charge-gain rate completion — MOSTLY BUILT (D-014 inc 2/5); spend-timing clock = inc 18.5

The gain channels exist (`approxCharges`, CalcPerform ~:1058: kill/hit/crit/per-hit/per-kill,
armour-break and heavy-stun with declared-event approximations from D2/D3). D-014 inc 5 built the
perfect-timing (PerfectEnduranceSupport) and combo-spend (AilithLineageSupport) channels; inc 2
built on-block (MagmaBarrier) and on-stun (WingBlast). Remaining: the spend-timing family
(ChargeRegulation `consume_frenzy_power_and_endurance_charge_every_x_ms`, OilBarrage
`electric_spit_empowered_channel_consume_power_charge_per_X_ms`) — **inc 18.5** implements it as
a periodic spend clock approximation.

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

**Geometry census triage (2026-12-09, task #11 D).** The ~39 unmapped geometry stats split in two:
(a) a **count subset** that would merge onto the live count channels (`ballistic_projectiles_always_bounce`
→ BounceCount, `number_of_projectiles_override` → ProjectileCount, `lightning_rod_number_of_chains_allowed`
→ ChainCount, `lightning_spear_additional_number_to_split_when_charged` / `mana_tempest_*_split_*`
→ SplitCount, `*_weapon_range` / `projectile_maximum_range_override` → Range) — buildable via the
Wildshards expected-count precedent, but each belongs to a specific gem (ClusterGrenade, ToxicGrowth,
ShockchainArrow, LightningSpear, Fireball…) whose optimizer reachability as main/aux skill is not
established, so a blind merge risks display-only misattribution; (b) the **true-geometry tail**
(cascade/contagion/sandstorm nova radius, placement ranges, dash/melee range, refire/aggro radius,
niche flags) — no hit-distribution model exists (§5 above), so these stay blocked until that model
is built. Adjudication: count subset deferred pending a reachability check per gem; true geometry
blocked on the hit-distribution model (large build, user-prioritised).

### 6. Warcry-echo monster power

`support_echoing_cry_warcry_monster_power_+%_final` (EchoingCrySupport): skill-side numeric mods
never reach the player-level WarcryPower read; needs a new propagation model.

Same dead-end class (triage 2026-12-09, task #11): `warcry_grant_break_X_armour_on_hit`
(Ferocious Roar) and the rest of the unmapped warcry census family (WolfArcticHowl
`wolf_warcry_*`, ArcticArmour stacks). These are warcry→empowered-attack grants; the armour-break
channel's `Condition:CanArmourBreak` gate reads only the MAIN skill's list (ConfigTab ifFlag), and
the warcry empowerment propagation exists only under `env.mode_buffs` (CalcPerform buff exports).
Mapping the stat onto the Armour Break sibling would put the flag on the warcry's own list where
nothing reads it in normal mode — display-only misattribution, zero build impact (the optimiser
never selects shapeshift-form warcries as the main skill). Needs the warcry-buff→attack
propagation model first.

### 7. Remnant orb / recovery share — BUILT (D-014 inc 3/4)

The ward-gain channel is built (window-15, `ffcafe122`); inc 3/4 built the remnant-orb recovery
terms (ward/life/mana recovery per second off kill/hit/crit rates x `ApproxRemnantPickupShare`,
CalcPerform doActorMisc, gated on `UseApproximations`). The FleetingRemnants/Harmonic Remnants II
additional-remnant chance is modelled as a spawn-count multiplier in the same term (D-014 inc 18.7,
`AdditionalRemnantChance`); the remaining conditional-spawn remnants (RipSupport conditioned spawn,
SelflessRemnants, Khatals CDR-on-collection) fold into later increments.

### 8. E4 remainder — support → player-defence routing

Steadfast's stun half is wired (D8). The remaining player-defence support stats are blocked on the
buffs→modDB merge decision (touches every defence read; the merge exists for buffs at
CalcPerform:3777; AilmentThreshold deferred on the calcLib.val zero-base).

### 9. One-offs that fail the ladder (D10 cheap-win sweep precedent)

- `recover_%_maximum_mana_on_cull` (ManaOnCullSupport): needs a new stat + consumer + display +
  spec for ONE gem stat — fails rung 1.
- `support_charged_shots_recover_%_mana_cost_on_use`: no cost-refund channel exists.
- Stun-threshold stats whose conditions have no config source (`Condition:PerformingAction` /
  `Condition:RunicFortress`): semantics not adjudicable offline. (Covers **Refutation**
  `runic_fortress_stun_threshold_+%_final[_per_10_ward_spent]` — task #11 #5.)

**Ward-spend / rune-conversion family — ADJUDICATED inert/thin (2026-12-09, task #11 #2–#4,#6–#8).**
The rate channel (`WardPerSecondCost`, CalcTriggers:1852) exists, but the family's converters do not
use it honestly. Rune-skill mechanics are **not modelled anywhere** in `src/Modules/` (grep
`runic_boost`/`runic_fortress`/`ward_block`/rune-pulse → nothing): **RunicReprieve** (ward-block
damage), **HealingRunes** (rune-pulse healing + ward-spent-per-pulse cap) and **FistOfKalguur**
(cost→ward rune-boost) have no scoring consumer — mapping them would be display-only misattribution.
The per-cast life/ward converters — **EternalMarch** (revive Minions with Life = %×ward spent; feeds
minion Life, but there is no minion-toughness model and the `OnMinionRevive` channel is player
recovery, not minion Life), **HollowShell** (ward spent → guard; guard is a per-hit absorb pool, not
a rate), **AnimusExchange** (spend life → recover ward; a per-cast skill conversion with no uptime
config, so it cannot fold into the rate-based `WardRegenRecovery` without a fabricated cast rate) —
have no bounded honest term either. All seven fold into later increments only if a rune-model /
minion-toughness model / cast-uptime config is built first. Census unchanged.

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

- **Nothing is ever blocked (D-014 charter + window-18 directive).** Missing mechanics are
  implemented as GUI-tagged approximations (`useApproximations` master toggle + `Approx*` options
  with guessed defaults + `ponytail:` comments), documented in `docs/phase-decisions.md`.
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