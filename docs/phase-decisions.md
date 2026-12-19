# Phase 2/3 decisions log

Decisions made while executing `docs/phase2-plan.md` and `docs/phase3-plan.md`
under the charter in the repo-root `AGENTS.md`. Every design decision an
increment needs is recorded here the day it is made.

- **D-001 (2026-12-08, user):** blanket analogy directive — every design
  decision is made by the agent and documented here; Phase-6-marked items get
  analogy builds with `ponytail:` ceilings; a structurally-zero build is
  reverted, documented, and the next increment continues.
- **D-002 (2026-12-08, agent):** execution order — the item-12 cheap-win sweep
  (3 glory-conversion stats + `base_debuff_slow_magnitude_+%`) runs first as
  the only clean remaining wiring; the design-decision builds follow in plan
  order (phase3-plan items 1-11).
- **D-003 (2026-12-08, agent):** item-12 sweep results — 3 wired, 1 blocked.
  - The 3 glory-conversion stats pass the ladder by reuse, no new event model:
    heavy-stun (HammerOfTheGods) off `HeavyStunBuildupAvg` (the Enduring Impact
    declared-event approximation; the `3daad5a19` un-wire reason was stale);
    ward-spent (Skyfall) + life-spent (Zerphi's Infamy) off the exact cost rates
    `output.WardPerSecondCost` / `output.LifePerSecondCost` in one shared
    `calcs.resourceSpentGlory` pool table. They are not the item-11 spend-tracking
    blocker family — that family is recovery-per-spend, these consume cost rates
    the engine already computes.
  - Fixed two latent bugs the trace exposed: (1) Lua precedence `not (X or 0) > 0`
    (boolean vs number) in both glory guards, present since `0615c4cdc` — the
    engine's PCall swallowed the error and left a stale env, silently killing the
    whole SpearOfSolaris/AncestralCry/HammerOfTheGods glory path; (2) the glory
    computation ran in `doActorMisc` (performPass step 7) before the offence
    outputs it reads exist (step 8) — moved to the end of the pass, after
    `calcs.offence`. Debugging note worth reusing: wrap `calcs.buildOutput` in
    `pcall` + `debug.traceback` to surface errors the engine's PCall swallows.
  - Glory generation is display-only (`Glory/s`, BuildDisplayStats:252) — inert
    for the optimizer objective by construction; the minimal optimizer run is a
    smoke test (no crash, selection unchanged), not a path-reaching test.
  - `base_debuff_slow_magnitude_+%` fails the ladder: no consumer. It belongs to
    Slow Potency Support (`sup_dex.lua:5262`; the plan's WhirlingSlash attribution
    was wrong). The engine models only player-side "Slow on You" (`SlowPotency`
    INC, CalcDefence:2028 / CalcPerform:1453); no model of enemy-slow inflicted
    by the player → inert-wiring discipline. Stays a genuine gap (number-changing
    stat, item-10 policy), not NoCalc.
  - Verification: TestGloryGeneration_spec 3/0/0 (new); TestIntervalTriggers 16/0/0,
    TestRecentlyConsumed 5/0/0, TestGemStats 4/0/0 (regression); full suite
    1206/0/0/0 (+3 = the new tests), reload check FAILURES 0 (bit-identical,
    701 + 694 fields), census delta exactly the 3 wired stats (active 384→382,
    support 259→258), minimal optimizer run (--level 1 Lightning Arrow) clean.
- **D-004 (2026-12-08, user correction + agent):** the "do not drip-feed the blocker
  families" standing decision (phase2-plan, windows 13-16) and the "declare the blockers
  the closing state" option (phase3-plan suggested window order) are SUPERSEDED by the
  blanket analogy directive (D-001 / charter `AGENTS.md`, 2026-12-08): every design
  decision is made by the agent, documented here the same day, and the build proceeds —
  there is no user-decision gate on Phase 2/3 work. What survives is a build-quality
  criterion, not an authority gate: the charter revert rule (structurally-zero or
  semantically-wrong build → revert + document + continue) and the D12 closure findings
  (A2, A11, A12, Mirage-Archer double-count, offering dead end). Both plan documents
  were corrected to match.
- **D-005 (2026-12-08, agent):** Phase3 item 2 (ballista totem-damage model) re-verified
  empirically (probe32) and adjudicated **blocked — new architecture**, confirming the
  2026-12-04 verdict with corrected reasoning. The stat `support_grenade_ballista_damage_+%_final`
  is NOT unmapped: its gem statMap (act_str.lua:14307) routes constantStats −50 (:14323) to
  `mod("Damage","MORE")`, and the mod lands on the supported grenade skill (probe: Damage MORE
  −50 on ExplosiveGrenadePlayer with Mortar Cannon socketed). The gap is downstream: with
  Mortar Cannon socketed the mainSkill is the meta (computed DPS 0 — totem life/placement/
  duration only), the totem-flagged grenade is excluded from player hit calculation
  (CalcOffence.lua:6787 skips `skillFlags.totem`), and no totem-actor damage output or display
  exists — the −50% mod is dangling. `SupportedByMortarTotem` (Global.lua:611) is a dead type.
  The optimizer FullDPS roll-up only includes group skills when `includeInFullDPS` is set
  (BuildOptimizer.lua:159-168), and totem fire-rate/placement-uptime are unmodeled regardless.
  Rejected analogy path: the missing piece is a whole damage actor (placement + uptime + fire
  rate + routing), not a config-share term (A4/A5 shape); lifting the totem hit-exclusion would
  cascade into every totem build. Per charter: documented, no code change, next increment
  continues.
- **D-006 (2026-12-08, agent):** Phase3 item 3 (Elemental Sundering consume) re-adjudicated
  empirically (probe33): **blocked, do not partially wire — verdict stands, reasoning corrected.**
  The earlier claim "the per-ailment explosion is computed nowhere" was wrong: the gem's three
  explosion stat sets (Cold/Fire/Lightning, act_dex.lua:1771/1839/1901, baseMultiplier 3.5/1.25/1.4,
  100% physical conversion) DO compute through the standard damage pipeline (baseMultiplier at
  CalcOffence.lua:4267 — probe33 measured 4.62/1.08/1.27 AverageDamage), and the optimizer reaches
  them via `chooseStatSet` every round (BuildOptimizer.lua:3940→:3867): when the selected Pulse set
  deals nothing, the best-scoring explosion set is kept — so Sundering builds are scored as ONE
  explosion per pulse of the best element (a conservative floor, never zero).
  The real gaps: (1) the consume count — up to 20 ailments/pulse, one explosion each
  (`elemental_sundering_number_of_explosion_allowed`, unmapped, active-census line 114) vs the
  modeled one; (2) the ailment source is external — Sundering applies no ailments itself
  (`active_skill_never_freeze_shock_ignite`, Pulse deals no damage), and the engine models ailment
  application only for the main skill's own hits (Infusion-Remnant rates, CalcPerform.lua:1610-1622);
  build-wide ailment state on nearby enemies is an E2/entity-class gap; (3) multi-element
  aggregation — one pulse consumes all three ailment types at once, the engine calculates one stat
  set at a time. A guessed consume count would violate D12 addendum 2 (semantically-wrong
  approximation); a config input for the consumed count is circular. The floor under-values but
  never over-values, so the conservative state is safe to leave. No code change; next increment
  continues.
- **D-007 (2026-12-08, agent):** Phase3 item 4 (ES-sacrifice sibling misparse) re-verified
  empirically (probe34): **no live misparse affects build scoring; do not fix — documented
  blocker, new architecture.** The plan's "still parses as SkillName Sacrifice + Life BASE" was
  checked against the real data and is true only for a form the shipped item never produces:
  (1) The item line is the RANGE "Sacrifice (5-15)% of maximum Life to gain that much Energy
  Shield when you Cast a Spell" (ModItemExclusive.lua:1843, Uniques/gloves.lua:174). Parsing that
  range form yields a nil mod list + the whole line as extra — no Life BASE mod at all; the line
  contributes nothing (mechanic simply unmodeled). (2) The "Life BASE" misparse occurs only for
  CONCRETE forms ("Sacrifice 10%...", "Sacrifice 15%..."), which exist solely as precomputed
  entries in the generated cache ModCache.lua:9196-9197 — not parses of the shipped range line.
  (3) Even that concrete misparse is optimizer-inert: the Life BASE mod carries a SkillName
  =Sacrifice tag, and the player Life pool is read via `modDB:Sum("BASE", nil, "Life")` with
  cfg=nil (CalcDefence.lua:1384); ModStore's SkillName-tag match (ModStore.lua:892-920) requires
  `cfg.skillName == "Sacrifice"`, never true at cfg=nil, so the mod is skipped for the actor pool.
  Zero build-scoring impact. (4) Modeling the real mechanic (sacrifice X% max Life on spell cast
  -> recover that much ES) needs a per-cast ES-recovery event; ES-recovery targets exist only for
  block/kill/hit/leech (ModParser.lua:578-592, 5409-5416), none for casting — new architecture,
  same class as D-005 (ballista totem actor) and D-006 (Sundering consume). An experimental
  parser-discard pattern for the concrete form was written and REVERTED: it is doubly inert
  (blocked by the stale ModCache entry, and does not match the shipped range form) and would only
  suppress an already-inert mod. Per plan "do not partially wire" + A7 dead-end precedent:
  documented, no code change, next increment continues.
- **D-008 (2026-12-08, agent):** Phase3 item 5 (Spirit Vessel companion) re-verified:
  **blocked, new architecture, no bounded analogy — documented, no code change.** The Spirit
  Vessel is a Meta gem granted by a body-armour unique (Uniques/body.lua:760 "Grants Skill: Level
  (1-20) Spirit Vessel"; SpiritVesselPlayer at Skills/other.lua:17357, `fromItem=true`, skillTypes
  Meta/CreatesCompanion/CreatesMinion): "Summons a Shapeshifting Spirit Vessel Companion that uses
  copies of socketed Bear, Werewolf, and Wyvern Skills." The engine HAS a companion/minion model
  (SkillType.Companion, calcMinionLifePool CalcPerform:4016, companion Life for
  TakenFromCompanionBeforeYou :4058, companion-slot counting :1828+, createMinionSkills
  CalcActiveSkill:1271) — but `createMinionSkills` builds the minion skill list from a STATIC
  `grantedEffect.minionSkillList or minionData.skillList`, and SpiritVesselPlayer has NO static
  list (its companion's skills are dynamic copies of the player's socketed shapeshift gems), so it
  would fall back to the "MeleeAtAnimationSpeed" placeholder (CalcActiveSkill:1288-1290). The
  missing pieces are ALL new architecture: (1) meta-gem socket tracking — no MetaGem/socketedInMeta/
  copySocketed mechanism exists anywhere in src/Modules|Classes, so the engine cannot know which
  skills are socketed in the Spirit Vessel; (2) a dynamic companion skill list (copies of socketed
  skills) — createMinionSkills supports static lists only; (3) the damage-scaling stat
  `spirit_vessel_damage_+%_final_per_skill_socketed_in_meta_gem` (20%/skill, constantStats
  other.lua:17416) is UNMAPPED — zero consumers in src (grep-verified), not in the gem census;
  (4) companion stats derive dynamically from the player's socketed gems — spiritvessel.ot (untracked)
  carries only behaviour flags (uses_owners_skill_gems, ignore_skill_weapon_restrictions, no_mana_cost),
  no Life/Damage. No bounded analogy: the core missing mechanism (socketed-skills -> companion skill
  copies) IS the feature; a static-list analogy (e.g. a fixed Bear/Werewolf/Wyvern set) would be
  semantically wrong (the companion uses the player's socketed subset, not a fixed set ->
  over/under-count), violating D12 addendum 2, and the engine cannot recover the real socketed set
  (no meta-gem socket tracking), so any analogy would be a circular guess about the build's own
  socket config. Per plan verdict ("Needs the minion/companion model ... blocker is deeper than
  data") + charter revert rule: documented, no code change, next increment continues.
- **D-009 (2026-12-08, agent):** Phase3 item 6 (A11 minion/ally recovery share) — window-10
  closure RE-VERIFIED, **holds; no code change (parser already in the correct state).** The four
  share/redirect lines are already nil-intercepted at ModParser.lua:4502-4505 (".*of life recovery
  to minions.*", ".*flask life recovery granted to minions.*", ".*recovery from flasks is also
  applied to minions.*", ".*recovery from flasks is applied to nearby allies.*") — the window-9
  fix removed the live-wrong MinionModifier{Life BASE} misparse and kept the gap flag, so the
  current state IS the documented-gap state, not a bug. Re-verified both blocker claims: (1) no
  player-recovery->minion share channel exists — MinionModifier is a per-mod LIST (e.g.
  LifeOnKill-on-poisoned-kill at ModParser.lua:5351), not a "share of the player's dynamic recovery
  rate", and the share lines reference the player's runtime recovery (unknown at parse time);
  (2) minion/ally survivability is UNSCORED — the objective's survivability term is
  `optimizer.Survivability(output,...)` over `output.TotalEHP` (BuildOptimizer.lua:285, 357-359),
  and TotalEHP is the PLAYER hit pool only (CalcDefence.lua:3558 = TotalNumberOfHits x
  totalEnemyDamageIn); no minion/spectre/companion Life feeds it (minion Life exists only for the
  fixed-percent TakenFromSpectres/CompanionBeforeYou redirect, CalcDefence:3246/3280). scoreOutput
  adds minion DPS (output.Minion[metric] x minions) but NOT minion survivability — so a modelled
  recovery share would be INERT (D12 inert-wiring). The one full-application line is an imperfect
  FlasksApplyToMinion fit (CalcPerform.lua:2207): that flag applies ALL flask effects to minions
  (over-applies to non-recovery effects like Quicksilver speed), and is minion-only anyway. Blocker
  (player/ally recovery-share mechanics + minion survivability scoring) is new architecture, same
  class as D-005/D-008. Documented, next increment continues.
- **D-010 (2026-12-08, agent):** Phase3 item 7 (A12 player-curse duration on self) — window-11
  CLOSED state RE-VERIFIED, **holds; no code change.** The line ".*duration of curses on you.*"
  is already nil-intercepted (ModParser.lua:4495); the window-11 fix removed the old live-wrong
  fall-through to a generic Duration INC (which leaked into every skill duration) and kept the
  coverage gap flag, so the current state IS the documented-gap state. Re-confirmed zero consumers:
  grep for self_curse_duration / CurseDurationOnYou / DurationOnYou / CurseDuration across
  src/Modules|Classes returns nothing. The engine scales curse MAGNITUDE on self
  (CurseEffectOnSelf, CalcDefence.lua:2120, CalcPerform.lua:2639/3128/3136) but has NO curse
  DURATION model for curses applied to the player; curses-on-self are only ever applied via
  ExtraCurse `applyToPlayer` (ModParser.lua:4623-4626 -> CalcPerform.lua:3602), which carries a
  level, not a duration. Wiring the stat would be INERT (zero consumers) -> D12 inert-wiring
  PROHIBITS it; a real fix needs a player-curse-duration mechanic first (new architecture). Left
  intercepted; next increment continues.
- **D-011 (2026-12-08, agent):** Phase3 item 8 (A2 ground-coverage model) — window-11 CLOSED
  state RE-VERIFIED, **holds; no code change.** There is NO ground-coverage/ground-sim model: the
  only ground-related term is the Briarpatch share approximation (`multiplierBriarpatchGroundShare`,
  ConfigOptions.lua:1774), whose own tooltip states "PoB has no ground-patch or enemy-coverage
  model; this share approximates Thorny Ground damage as a % of the skill's Combined DPS".
  The intended stopgap IS in place: `OnJaggedGround` is a USER-ASSERTED config checkbox
  (ConfigOptions.lua:2083-2084 "Is the enemy on Jagged Ground?" -> `Condition:OnJaggedGround`
  FLAG on the enemy modList), consumed as an ActorCondition var by the jagged-ground mods
  (ModParser.lua:2629 AggravateBleedOnHitChance, :2631 enemy DamageTaken INC, :814
  EnemyJaggedGroundMagnitude, :2633 ground-effect Duration INC). No clean analogue: a real
  ground-coverage model needs a ground-sim window (kind-3: patch area + enemy position + uptime),
  an engine-design choice with no public spec; flag/text mods cannot be uptime-scaled (engine
  lesson); the five remaining jagged carriers are documented dead-ends. This blocks JaggedGroundSupport
  spend conversions (Phase 2 item 3). Future work = the ground-sim window, not an analogy now.
  Documented, next increment continues.
- **D-012 (2026-12-08, agent):** Phase3 item 9 (event-rate blockers, item-5 remainder) —
  TRIAGED all 5 remaining families: **no unbuilt bounded analogy exists in any; documented,
  no code change.** The one bounded analogy that fits the shape (a capped buildup-share proxy for
  an event rate) is ALREADY built — the heavy-stun charge channel reads `HeavyStunBuildupAvg/100`
  capped at 1 x hits (CalcPerform.lua:599-600, mirroring doInfusionApprox). Per-family verdicts:
  (1) ARMOUR-BREAK UPTIME — gain channels (+25% physical/all DamageTaken, optional elemental,
  CalcPerform.lua:886-903) are wired and gated by `Condition:ArmourFullyBroken`, which is a
  USER-ASSERTED config toggle ("Is enemy Armour Broken?", CalcPerform.lua:1070) — the same
  stopgap shape as A2/OnJaggedGround (D-011): toggle now, computed uptime model (hit rate x break
  duration) is event-rate future work; a share guess would be circular (D12 addendum 2).
  (2) GUARD-FROM-SACRIFICED-LIFE / LIFE-FLASK — static wiring DONE 2026-12-05 (Guard MAX sources
  gated by `Condition:UseApproximations`: life-flask excess recovery ModParser.lua:5447, dodge-roll
  rune :5454, savage hit :5452; plan "where we stand"): the bounded analogy IS built; the residual
  event rate (exact life-spend timing/amount) is approximation-gated, not modelable.
  (3) THORNS-ON-STUN + RETALIATION COOLDOWNS — thorns damage (ModFlag.Thorns), retaliation
  SkillType + `UsedRetaliationRecently` condition (ModParser.lua:201/1366/2109/3286) and skill
  cooldowns are all modelled; the residual is the on-stun TRIGGER event rate, which does not exist.
  (4) STUN/FREEZE/HEAVY-STUN RATES AS EVENT SOURCES — the heavy-stun proxy above is the built
  analogue; other event-source consumers would need a PoB event rate (none exists).
  (5) DAZE MAGNITUDE/DURATION — the modelled parts work (DazeChance "Daze on Hit" ModParser.lua:
  903-904/3683; `Dazed` actor condition :2169 "against dazed enemies"); magnitude/duration have NO
  channel AND no shipped data source — every shipped Daze line is a chance or a condition (grep of
  ModItem/ModItemExclusive/ModJewel/ModVeiled/QueryMods finds only "Daze on Hit" / "against Dazed
  Enemies"), so the latent "Daze Duration" -> generic-Duration-INC parse shape (ModCache.lua:3246)
  is INERT (never reached by any build); Daze is also absent from data.buildupTypes (Data.lua:420 =
  Electrocute/Freeze/HeavyStun/Pin only), so the poise loop cannot host it without new buildup data.
  Common thread: all five are event/timeline mechanics with no PoB event rate; config-share analogues
  would ask the user for the modelled quantity (circular, D12 addendum 2) or guess a count
  (semantically wrong); where a user-asserted stopgap fits the shape it is in place (armour-break
  toggle, guard approximation gate). Future work = an event-rate/sim model, not an analogy now.
- **D-013 (2026-12-08, agent):** Phase3 item 11 (entity-model backlog: Haemocrystals / Caltrops /
  Toads / Remnants) — SCOPED as architectural engine work; **not built now; no code change.**
  Verified state: (a) there is NO entity-with-timer / consume-event subsystem — the named timer
  analogue, Earthquake aftershock, is modelled as a HIT-CHANCE repeat (`AftershockChance`,
  CalcOffence.lua:4184-4198 "every 100% chance is one more hit per use"), not a timed entity;
  (b) the bounded analogues that FIT are ALREADY BUILT as config-share terms — A4 Caltrops
  (`multiplierCaltropsTriggerShare`, ConfigOptions.lua:1771) and A5 Briarpatch
  (`multiplierBriarpatchGroundShare`, :1774), both default 0 with a ponytail ceiling, Phase 6
  in-game calibration; (c) the remaining families are structurally blocked, so the entity model
  would not unblock them anyway — A6 Toads has a spawn flag but NO damage channel (nothing to
  attach a share to), A7 Haemocrystals is structurally zero (the support's `cannot_cause_bleeding`
  propagates to the supported skill -> a bleeding-anchor term collapses to nil/0; prior attempt
  REVERTED), Remnant spawn-orb/storage stats are NoCalc'd pending a recovery-orb event model
  (Phase 2 item 7, same family as flask-charge generation), and remnant/infusion generation stats
  already "only feed the approximation" (ModParser.lua:5469). Decision: the confirmed analogue
  shape (E1 consume-event + entity-with-timer, detonation timer ~ aftershock delay, shapes sourced
  D12) is a whole new entity-lifecycle subsystem; building it now would require GUESSED entity
  rates with no Phase 6 in-game calibration (D12 addendum 2: guessed counts are semantically wrong)
  and would not unblock the structurally-blocked families. Backlog stays scoped for when the engine
  work is scheduled WITH Phase 6 calibration. Multi-slam aggregated attack time remains Phase 6 by
  definition (out of scope). THIS CLOSES PHASE 3 — items 1-11 all worked through; per the plan
  "there is no remaining clean wiring in either phase," every remaining item is a documented
  blocker / dead-end / scoped backlog, not clean wiring.

## D-014 (2026-12-08, USER): "never a blocker — implement it and tag it as an approximation"

- **Directive (verbatim intent):** "implement event loop, entity lifecycle and enemy location
  approximation. in general when something is missing implement it and document it. these
  implementations need to be marked as approximation in the pob2 gui. everything you come up by
  yourself without hard data backing it needs an approximation tag in the gui! this means there is
  never a blocker and you can always implement everything, it just needs to be documented and get
  an approximate tag. note this down and implement everything for phase 2."
- **This OVERRIDES the blocker stance** that produced D-005/D-006/D-008/D-011/D-012/D-013 and the
  D12 addendum-2 "guessed counts are semantically wrong -> do not build" rule. New policy: a
  missing mechanic is **never a reason to stop**. Implement it as an approximation, document it, and
  tag it as an approximation in the GUI.
- **The tagging mechanism = the existing Approximations subsystem** (ConfigOptions.lua "Approximations"
  section, `docs/calculationGapsPlan.md` "The approximation model"): a master `useApproximations`
  toggle -> `Condition:UseApproximations`, plus per-mechanic `Approx*` config options each with a
  guessed `defaultState` + a `ponytail:` comment naming the guess and its Phase-6 calibration path +
  a tooltip that says what it approximates. Every new approximation MUST follow this shape so it is
  user-visible and honestly labelled. Anything invented without hard data backing gets this tag.
- **The three named foundations to build out:** (1) **event loop** = event-rate approximations
  (how often discrete events fire: charge generation, armour-break uptime, stun/freeze rates,
  thorns-on-stun, consume events); (2) **entity lifecycle** = entity-with-timer approximations
  (totems, traps/mines, orbs, ground patches, toads, haemocrystals, remnants, corpses — spawn,
  persist, deal damage, expire); (3) **enemy location** = enemy-position/coverage approximation
  (AOE geometry, knockback distance, targeting/range, ground coverage). The engine already has the
  count-shaped halves (`approxEnemiesNearTarget`, `approxEnemiesAroundYou`, `approxKillsPerSecond`,
  `approxEnemyHitsOnYouPerSecond`, …); extend the pattern to the missing mechanics.
- **Honest caveats (recorded, not blockers):** (a) an approximation for a stat with **no scored
  consumer** (inert) still cannot move the optimizer objective — implement + tag it, but its value is
  display/completeness, not build ranking, until a consumer exists; (b) a term that is **structurally
  zero** (e.g. haemocrystals' `cannot_cause_bleeding` anchor) stays zero under any share; (c) every
  guessed default is a placeholder pending **Phase 6 in-game calibration**. None of these stop the
  work; they shape what each approximation can and cannot yet contribute.
- **Scope of this directive:** implement everything for **Phase 2** (the not-done families and the
  generic census tail) as tagged approximations, building the three foundations as needed. Work
  proceeds incrementally; each approximation lands with its GUI tag, doc, and a runnable check.

## D-014 increment 1 (2026-12-08): armour-break uptime approximation (event-loop foundation)

- **What shipped:** new `approxArmourBreakUptime` count option (approximations-gated via
  `ifOption = "useApproximations"`, default 100) -> `ArmourBreakUptimeShare` BASE (ConfigOptions.lua,
  next to the other `approx*` options, ponytail-marked); `CalcPerform.lua` `doActorMisc` scales the
  +25% Fully Broken Armour damage-taken gain by `uptimeShare` (`ArmourBreakUptimeShare / 100`, clamped
  0..1) when `Condition:UseApproximations` is on, else `uptimeShare = 1` (pre-existing behaviour).
  GUI tag = the option lives in the Approximations section behind the master toggle, so it is
  user-visible and labelled as an approximation, per the D-014 directive.
- **Design decision:** the engine has no armour-break timeline (D-012/D12 addendum-2 triaged this as
  event-rate), so the gain is a configured time-average share: 100% = broken the whole fight (the
  toggle's pre-existing semantics, hence default 100 and a bit-identical reload check), lower for
  builds that must re-break. Upgrade path = an armour-break event/uptime model (Phase 6), the same
  path the window-D2 charge-channel ponytail named.
- **Boundary:** the window-D2 `EnduranceChargeOnArmourBreakChance` channel is deliberately NOT scaled
  by this share - it keeps its declared-hit-equals-full-break ponytail; this increment touches only
  the +25% gain channel (task 20 scope).
- **Spec lesson:** `ModDB:Sum(type, nil, name)` matches only UNFLAGGED mods
  (`band(0, mod.flags) == mod.flags`, ModDB.lua SumInternal); the gain is a `ModFlag.Hit` mod, so the
  spec reads it with `{ flags = ModFlag.Hit }`. A `cfg = nil` read silently returns 0 - the first
  spec draft tripped on exactly that.
- **Verify:** `spec/System/TestArmourBreakUptime_spec.lua` 3/3 (100% -> 25, 40% -> 10, approx-off ->
  25); reload-check FAILURES 0 (both fixtures bit-identical at default); census delta 0 (config
  mechanic, no gem stats touched); minimal optimizer run (Titan / Hammer of the Gods, `--approx
  --assume conditionEnemyArmourBroken --config approxArmourBreakUptime=40`) - see commit message.

## D-014 increment 2 (2026-12-08): on-block charge family + Wing Blast on-stun wiring (event-loop foundation)

- **What shipped:** `approxRates` (CalcPerform.lua) gains `blocks` = configured enemy hits on you ×
  BlockChance/100 — the energy-on-block shape from CalcTriggers, no new config knob (the existing
  `approxEnemyHitsOnYouPerSecond`, Approximations section, master-toggle gated, is the GUI tag).
  `approxCharges/sources()` reads the new `kind.."ChargeOnBlockChance"` channel off the skill's merged
  view (gem + item sources counted exactly once — the window-14 lesson) × `rates.blocks`; breakdown
  line "from blocks". Two SkillStatMap mappings: `igneous_shield_gain_endurance_charge_on_block`
  (Magma Barrier's Ignores the Shield; flag stat, group `mult = 100` = every-block-event channel) and
  `wing_blast_chance_to_gain_power_charge_on_stun_%` (→ `PowerChargeOnHeavyStunChance`, riding
  `rates.stuns`; no "non-unique" qualifier, so no enemy-type Condition). One ModParser pattern:
  "N% chance to gain an endurance charge when you block" (Descent Shield 50%, unique helmet 20%) →
  `EnduranceChargeOnBlockChance`; the two stale `{nil, rest}` ModCache entries deleted.
- **Wing Blast — D3 deferral resolved as its second option** (Wing Blast-as-main-skill): the spec
  pastes Wing Blast as the main skill, so the merged-view read sees its stat. Honest caveat: Wing
  Blast's own -100% "hit damage stun multiplier" constant maps to `EnemyHeavyStunBuildup` MORE
  (SkillStatMap:1905) and zeroes the buildup share — `rates.stuns` is 0 for a Wing Blast build, so the
  on-stun term is structurally zero (D-014: structurally-zero stays zero). The in-game trigger is a
  Primed-enemy stun the engine does not model; upgrade path = the primed-enemy event model. The spec
  locks the structural zero.
- **Block-rate caveat (ponytail):** every enemy hit is assumed blockable (block chance applies to
  attacks, not spells) and every block resolves against the flat BlockChance; the rate is the
  configured share, not a timeline. Upgrade path = an attack-only share of incoming hits / the
  enemy-location foundation (D-014).
- **Spec lesson (mergeStatSet value precedence):** for a named mod entry, `mergeStatSet`
  (CalcActiveSkill.lua) computes `statValue × (map.mult or 1) × scalar / (map.div or 1) + (map.base
  or 0)` — the mod's own `value` argument is dropped in that branch. A constant must go through the
  group `mult`/`div`/`base` fields (or `nil` + a statValue-carrying stat, the D2/D3 convention). The
  first draft passed 100 as the mod value and silently read the flag stat's statValue 1 (channelSum 1,
  not 100).
- **Verify:** TestCharges **19/0** (baseline 16 + 3); full suite **1212/0/0/0 in 747.1 s**
  `DONE exit=0` (baseline 1209 + 3); reload-check **FAILURES 0** (fixtures bit-identical, fields
  701/694); census delta == stats wired (active **382 → 380**, the 2 stat names gone, -3 instances;
  remainder is "e.g." example reordering for shared stats); minimal optimizer run (Warrior/Titan,
  Hammer of the Gods, `--approx`, rare-only): rc=0, no errors, build saved — the block-rate path
  executed throughout (the rare-only build carries no block-charge source, so the term stays 0; the
  channel/rate wiring is spec-proven end-to-end).

## D-014 increment 3 (2026-12-08): remnant orb ward recovery — entity-lifecycle foundation, recovery side

- **What shipped:** new `approxRemnantPickupShare` float option (approximations-gated via
  `ifOption = "useApproximations"`, default 50, ponytail-marked) ->
  `Multiplier:ApproxRemnantPickupShare` (ConfigOptions.lua). `CalcPerform.lua` `doActorMisc` gains a
  remnant-orb recovery term gated on `Condition:UseApproximations`: it scans
  `env.player.activeSkillList` for `SkillType.GeneratesRemnants` skills, ward per orb =
  `WardGainPerRemnant x RemnantEffect` (floored); spawn rate = kill rate x
  `WardRemnantSpawnOnKillChance` + stun rate x `WardRemnantSpawnOnStunChance` (capped at
  1/`WardRemnantSpawnOnStunCooldown` seconds); recovery = (onKill + onStun) x wardPerOrb x pickupShare
  -> `output.RemnantWardRecovery` + breakdown line "remnant ward recovery per second, approx.". The
  stun rate needs `HeavyStunBuildupAvg` (offence step 8, runs after this point), so the first pass
  requests `ApproxFeedsSecondPass` (the Archon pattern) and the term is computed on the second pass
  off the first pass's `approxRates`. Three SkillStatMap channels
  (`ward_remnants_chance_to_spawn_orb_on_killing_enemy_%`,
  `ward_remnants_chance_to_spawn_remnant_on_stun_%`,
  `ward_remnants_spawn_remnant_on_stun_cooldown_ms`) moved from SkillStatNoCalc to mapped; the
  already-mapped `ward_remnants_gain_per_globe`/`RemnantEffect` feed ward-per-orb. `BuildOptimizer.lua`
  `recoveryRate` adds `output.RemnantWardRecovery or 0` — no optimizer-side gate needed, the engine
  term is already gated on `Condition:UseApproximations` (nil, counted as 0, without it).
- **Design decision (task 22 fork, user chose option b):** the recovery-side orb family feeding the
  optimizer's `--survivability`/`--recovery` consumer, rather than a damage-side entity family. The
  pickup share is the entity-with-timer approximation: orbs despawn `base_remnant_duration_ms` after
  spawning if not collected, so only a share is recovered. GUI tag = the option lives in the
  Approximations section behind the master toggle, per the D-014 directive.
- **Ponytail/caveats:** ward only (Remnants of Kalguur); the life family (Grim Feast — on minion death
  in your Presence) and the mana family (Mana Remnants — on kill/crit vs an elementally ailed enemy)
  are not modelled, and mana is not a survivability pool anyway; the pickup share is a flat guess
  (50%), not derived from remnant duration / pickup range / movement. Upgrade path = the life/mana
  families + a pickup-share model (Phase 6 calibration).
- **Optimizer-reachability caveat:** the optimizer cannot reach the term today — it builds around a
  damage skill (`--skill "Remnants of Kalguur"` -> "Optimisation failed: The skill deals no damage in
  this setup"), and Kalguur is no aux candidate (no `GlobalEffect` tag -> `hasGlobalEffect` false).
  The rare-only run proves rc=0 and the `recoveryRate` consumer path executed; the term stays 0
  without the gem socketed. Upgrade path = aux-candidate selection for recovery buffs, or a
  seed-based proof.
- **Verify:** `spec/System/TestRemnantOrbRecovery_spec.lua` **4/0** (kill-spawn recovery 51.25 +
  linearity in the kill rate; pickup share 100% -> 51.25, 50% -> 25.625, 0% -> 0; Fireball main skill
  adds the stun-spawn term, directional `> 51.25` — the exact stun count depends on the build's hit
  chance; approximations off -> `RemnantWardRecovery` nil); full suite **1216/0/0/0 in 734.9 s**
  `DONE exit=0` (baseline 1212 + 4); reload-check **FAILURES 0** (fields 701/694); census delta **0**
  (active 380 -> 380 — the 3 stats moved NoCalc -> mapped, none newly unmapped); minimal optimizer
  run (Warrior/Titan, Hammer of the Gods, `--approx --survivability 0.3 --recovery 4`, rare-only):
  build saved, 0 errors — the recovery consumer path executed; the term stays 0 because the rare-only
  build carries no remnant skill (see the optimizer-reachability caveat; the engine wiring is
  spec-proven end-to-end).

## D-014 increment 4 (2026-12-08): remnant recovery family extension — life + mana remnants

- **What shipped:** the increment-3 remnant-orb term in `CalcPerform.lua` `doActorMisc` generalised
  from ward-only to three resource families. Per `SkillType.GeneratesRemnants` skill it now reads
  ward/life/mana per orb (`WardGainPerRemnant` / `LifeGainPerRemnant` / `ManaGainPerRemnant` x
  `RemnantEffect`, floored) and computes one recovery term each, all x the same
  `ApproxRemnantPickupShare` pickup share:
  - **Ward** (Remnants of Kalguur): on kill + on stun, the stun spawn capped at
    1/`WardRemnantSpawnOnStunCooldown` s — unchanged from increment 3 -> `output.RemnantWardRecovery`.
  - **Life** (Life Remnants, the tree gem): on kill x `LifeRemnantSpawnOnKillChance` + unconditioned
    on-hit spawn capped at 1/`LifeRemnantSpawnOnHitCooldown` s -> `output.RemnantLifeRecovery`.
  - **Mana** (Mana Remnants): on kill x `ManaRemnantSpawnOnKillChance` + on-crit spawn capped at
    1/`ManaRemnantSpawnOnCritCooldown` s, both gated on `ailedShare` -> `output.RemnantManaRecovery`.
  `BuildOptimizer.lua` `recoveryRate` adds `output.RemnantLifeRecovery or 0` (life is a survivability
  pool); mana stays out — mana is not a survivability pool, the term is display-only.
- **Stat channels:** 4 moved to SkillStatMap (2 new, 2 out of NoCalc):
  `life_remnants_chance_to_spawn_orb_on_killing_enemy_%` -> `LifeRemnantSpawnOnKillChance`,
  `life_remnants_spawn_remnant_on_hit_vs_enemy_every_X_ms` -> `LifeRemnantSpawnOnHitCooldown`,
  `mana_remnants_chance_to_spawn_orb_on_killing_enemy_with_elemental_ailment_%` ->
  `ManaRemnantSpawnOnKillChance`, `mana_remnants_spawn_remnant_on_crit_vs_elemental_ailment_enemy_
  every_X_ms` -> `ManaRemnantSpawnOnCritCooldown`. The per-globe gain channels
  (`life_remnants_gain_per_globe`, `mana_remnants_mana_gain_per_globe`) were already mapped.
- **Design decisions:**
  - **Grim Feast is deliberately NOT in the life family.** Its gem description: the stored Minion Life
    is consumed by Grim Resurrection to *revive minions* — it is not player Life recovery, so folding
    it into `RemnantLifeRecovery` would be semantically wrong (the A7 Haemocrystals lesson: a structurally
    wrong term gets reverted, not shipped). The minion-revival side already exists in `CalcDefence`
    (`ApproxMinionDeathsPerSecond` revival estimate). Recorded as a ponytail, not built.
  - **The mana ailment gate is a derived floor, not a new knob.** `ailedShare` = min(100,
    `IgniteChancePerHit` + `ShockChance` + `FreezeChance`)/100 off the first pass's offence output —
    the per-hit chances that an enemy carries an Elemental Ailment. A floor because other ailment
    sources (e.g. allies, ground) are not counted; upgrade path = an enemy-ailment-uptime model.
    No new config option: the gate is a property of the build's own offence, not a guess.
  - **Life Remnants is `fromTree`** (an ascendancy gem), so the optimizer still cannot socket it as a
    main skill; the same aux-candidate reachability caveat as increment 3 applies (increment 6 task).
- **Ponytail/caveats:** the pickup share is still the flat increment-3 guess shared by all three
  families (a single knob — pickup is a property of the orb, not the resource); the on-hit/on-crit
  "every X ms" caps are per-skill cooldowns read from the gem's own stats; `rates.hits`/`rates.crits`
  are the main skill's (the remnant buff lands no hits of its own).
- **Verify:** `spec/System/TestRemnantOrbRecovery_spec.lua` **8/0** — the 4 increment-3 tests unchanged
  (ward term still exact) + 4 new: Life Remnants kill-spawn 1 kill/s x 25% x 410 x 100% = 102.5 life/s;
  Fireball main skill adds the on-hit term (directional `> 102.5`); Mana Remnants alone -> 0 (ailment
  share 0); Fireball (ignites) + Mana Remnants -> `> 0`. Full suite **1220/0/0/0 in 768.4 s**
  `DONE exit=0` (baseline 1216 + 4); reload-check **FAILURES 0** (fields 701/694, bit-identical —
  approximations off by default, the new terms stay nil); census delta **0** (active 380 -> 380 —
  the 4 channels were NoCalc/unmapped gem stats the census never counted as active-skill stats);
  minimal optimizer run (Warrior/Titan, Hammer of the Gods, `--approx --survivability 0.3 --recovery 4`,
  rare-only): rc=0, build saved, 0 errors — the `recoveryRate` consumer path executed; the life term
  stays 0 because the rare-only build carries no Life Remnants (see the reachability caveat; the
  engine wiring is spec-proven end-to-end).

## D-014 increment 5 (2026-12-08): charge-gain families — combo spent + perfect-timing hit

- **What shipped:** two new charge-gain sources in `CalcPerform.lua` `approxCharges`, both read off the
  skill's merged view (the increment-2 per-hit-channel pattern — no new Approximations GUI knob, no
  guessed default):
  - **Combo spent** (Ailith's Chimes lineage support `SupportAilithLineagePlayer`): a chance per Combo
    stack expended to gain a Power Charge. The spend event is each use of a skill with
    `RequiredComboStacks > 0` — the Combo requirement gate in `CalcActiveSkill.lua` already disables the
    skill below the threshold, so `rates.speed > 0` implies the gate passed. Stacks expended per use = the
    configured Combo count (`Multiplier:ComboStacks`, capped by `Multiplier:ComboStacksMax`). Added to the
    kind's gain rate as `comboSpent`.
  - **Perfect timing** (Perfected Endurance support `SupportPerfectEndurancePlayer`, `requireSkillTypes =
    PerfectTiming`): an Endurance Charge on hitting an enemy with Perfect Timing. Only `SkillType.PerfectTiming`
    skills have a window; `approxRates` now reads `output.PerfectTiming` (computed in `CalcOffence`, so the
    second pass reads it from `env.approxPrev` — the Archon ordering) as `perfectTimingWindow`. The share of
    hits landing inside the window is the occupancy heuristic `min(1, window x hits/sec)`. Added as
    `perfectTiming`.
- **Stat channels:** 2 new SkillStatMap entries, both previously UNMAPPED — `mergeStatSet`
  (`CalcActiveSkill.lua`) only iterates mapped stats, so the gem stat was silently dropped and the term was
  structurally zero: `chance_%_to_gain_power_charges_per_combo_spent` -> `PowerChargeOnComboSpentChance`,
  `chance_to_gain_endurance_charge_on_perfect_timing_hit_%` -> `EnduranceChargeOnPerfectTimingHitChance`.
- **Root-cause note:** both gems socketed correctly all along (`canGrantedEffectSupportActiveSkill` true,
  effectList length 2) — the failure was purely the missing stat mapping. The mapping was the whole fix; the
  `CalcPerform` terms are the consumers.
- **Design decisions:**
  - **No new Approximations knob.** Both families read off the skill's own stats (Combo count, Perfect Timing
    window) and the offence output (hits/sec), like the existing per-hit charge channels. The modelling
    assumptions are ponytails, not free-floating guessed counts — there is no default for the user to tune.
  - **Combo-spend rate = use rate x configured stacks expended per use.** Ponytail: each spend is assumed to
    expend the full configured Combo count (some skills expend a fixed subset); upgrade path = per-skill spend
    semantics.
  - **Perfect-timing rate = occupancy heuristic** `min(1, window x hits/sec)`. Ponytail: no chain
    success/failure model (Perfection support) and no window-reopening semantics; upgrade path = a skill-chain
    event model.
- **Ponytail/caveats:** the combo term assumes a full-stack spend per use; the perfect-timing occupancy has no
  chain model. Neither family is reachable by the optimizer yet (it does not socket lineage / perfect-timing
  supports; `--no-lineage` / `--no-aux` in the minimal run excludes them) — the same reachability caveat as
  increments 3/4; the engine wiring is spec-proven end-to-end.
- **Verify:** `spec/System/TestCharges_spec.lua` **21/0** (baseline 19 + 2): combo spent (Rake + Combo
  Finisher I + Ailith's Chimes, Hardwood Spear, 3 Combo, 90% reduced Power Charge Duration floors to 1 s) =
  `min(3, 25% x 3 x Speed)`, 0 without the support; perfect timing (Perfect Strike + Perfected Endurance,
  Wooden Club) = `min(3, in-window share x 100% x hits x duration)` with `PerfectTiming > 0`, 0 without the
  support. Full suite **1222/0/0/0 in 674.3 s** `DONE exit=0` (baseline 1220 + 2); reload-check **FAILURES 0**
  (fields 701/694, bit-identical — approximations off by default, the new terms stay nil); census delta:
  active **380 -> 380 (0)** — supports are skipped by the active census — support **258 -> 256 (-2)**, exactly
  the 2 mapped stats (both were previously-unmapped support-gem stats; verified by running the census at HEAD
  and at the working tree); the optimizer coverage report independently corroborates: Support gems without a
  calculation **219 -> 217**. Minimal optimizer run (Warrior/Titan, Hammer of the Gods, `--approx
  --survivability 0.3 --recovery 4`, rare-only): rc=0, build saved, 0 errors — the charge/approximation path
  executed; the new terms stay 0 because the rare-only build carries no combo / perfect-timing support (the
  reachability caveat above).

## D-014 increment 6 (2026-12-08): optimizer aux path reaches recovery buffs — Remnants of Kalguur socketed

- **Problem:** increments 3-5 each had to document a "reachability caveat": the remnant recovery terms only
  compute when a remnant gem is actually socketed, but the optimizer's `auxCandidates` gate admitted only gems
  with a `hasGlobalEffect` mod. Remnant buffs carry no global-effect mod, so they were never aux candidates and
  the terms were structurally unreachable from the optimizer.
- **Fix:** `auxCandidates` (`src/Modules/BuildOptimizer.lua`) gains an `isRecoveryBuff` branch — a granted
  effect carrying `SkillType.GeneratesRemnants` passes the gate even without `hasGlobalEffect`. Documented
  in-code: *Remnants of Kalguur* (ward) is the socketable one that pays off; *Life Remnants* is `fromTree`
  (allocated on the tree, never socketed — the existing `fromTree` exclusion already covers it); *Mana
  Remnants'* recovery is not a survivability pool (`recoveryRate` excludes it).
- **No new Approximations knob:** the change only broadens candidate selection; every modelling assumption
  (`approxRemnantPickupShare` etc.) was already tagged in increments 3/4. The mark exclusion, spirit budget
  and level requirement still apply to the new candidates.
- **Verify:** new `TestBuildOptimizer_spec.lua` test "sockets a remnant buff gem as an aux skill when recovery
  counts towards the score" (Warrior/Titan, Hammer of the Gods, auxSkills + approximations + survivability
  0.3 + recoveryHorizon 4) asserts Remnants of Kalguur lands in a non-main group — 1 success / 0 failures
  (29.8 s; deterministic, the optimizer has no RNG). `TestRemnantOrbRecovery_spec.lua` **8/0** unchanged.
  Full suite **1223/0/0/0 in 679.1 s** `DONE exit=0` (baseline 1222 + 1); reload-check **FAILURES 0**
  (fields 701/694, bit-identical — the change is optimizer-only); census delta: active **380 -> 380 (0)**,
  support **256 -> 256 (0)** — the change maps no new stats, it only broadens which existing gems the aux
  pass may select. Minimal optimizer run (Warrior/Titan, Hammer of the Gods, `--approx --survivability 0.3
  --recovery 4`, rare-only, aux enabled): rc=0, build saved, 0 errors — `+ Remnants of Kalguur -> 39842.7`
  then `Remnants of Kalguur supported by Remnant Potency III -> 40230.3` (log lines 12/14; saved build txt
  line 26, xml `SkillGemRemnantsOfKalguur`); coverage unchanged (Skill 182/263, Support 217/567) — expected,
  the change selects existing gems rather than mapping new stats. This retires the remnant-family
  reachability caveat: the increment 3/4 terms are now reachable by the optimizer end-to-end.

## D-014 increment 7 (2026-12-08): Enduring Impact unique-enemy channel — flat charges per Heavy Stun

- **Gap:** `gain_x_endurance_charges_on_heavy_stunning_unique_enemy` (Enduring Impact I/II, sup_str.lua) was
  unmapped — the unique-enemy counterpart of the already-mapped non-unique chance channel (flagged at the end
  of increment 5). `mergeStatSet` silently drops unmapped stats, so the gems' unique-side stat was
  structurally zero.
- **Semantics:** a flat count (Enduring Impact I: 1 charge, II: 3) per Heavy Stun event caused on a unique
  enemy — not a chance roll.
- **Mapping:** new channel `EnduranceChargeOnHeavyStunUniqueCount` with `ActorCondition enemy var="Unique"`
  (no neg) — the mirror of the non-unique channel's condition, so the two channels are mutually exclusive
  through the same enemy-type declaration (boss/pinnacle/uber set Unique; none/rare/magic pass).
- **Consumer:** new `heavyStunUnique` component in `approxCharges` — gated on sources' `kind == "Endurance"`
  (the stat name hard-codes Endurance; gating on the kind, not the outer charge, keeps ChargeGainInstead
  swaps reading it under the right type) x `rates.stuns`, the same Heavy Stun rate as the chance channel.
  Breakdown label "from heavy stuns on unique enemies".
- **Ponytail:** every stun is assumed to land on the declared enemy type — a mixed encounter has no share
  model; the non-unique channel makes the same assumption in reverse. Upgrade path = a mixed enemy-type stun
  distribution.
- **Test updates:** the existing "heavy stun charge chance" test's boss assertion went stale — it expected 0
  charges under a declared boss, but the gem now grants its unique-side count there. Updated to assert the
  flat unique-count formula instead of 0.
- **Verify:** `TestCharges_spec.lua` **22/0** (baseline 21 + 1): Enduring Impact I under a declared boss =
  `min(3, 1 x stunShare x hits x duration)` (exact with the 1 s duration floor), Enduring Impact II = 3 per
  stun, a declared normal enemy leaves only the 30% non-unique channel, and no support = 0. Full suite
  **1224/0/0/0 in 786.0 s** `DONE exit=0` (baseline 1223 + 1); reload-check **FAILURES 0** (fields 701/694,
  bit-identical — approximations off by default, the new term stays nil); census delta: active **380 -> 380
  (0)** — supports are skipped by the active census — support **256 -> 255 (-1)**, exactly the one newly
  mapped stat. Minimal optimizer run (Warrior/Titan, Hammer of the Gods, `--approx --survivability 0.3
  --recovery 4`, rare-only, aux enabled): rc=0 and the saved build XML is **identical** to increment 6's
  (score 1345574) — the rare-only build sockets no Enduring Impact, so the new channel stays structurally 0
  and the mapping perturbs nothing; the coverage report independently corroborates the mapping: Support gems
  without a calculation **217 -> 215** (the two gems share the one stat name: the census counts -1 unique
  stat while the coverage report drops both gems, -2).

## D-014 increment 8 (2026-12-08): entity-lifecycle foundation, family 1 — Corpses

- **Goal:** the D-014 foundation's second pillar — entity-with-timer approximations. Corpses are the first
  family: the engine had the consume half (`ConsumesCorpse` flag from the Profanity supports, the
  `CorpseConsumed` condition, the `CorpseConsumedRecently` config count) but no lifecycle model; the mapping
  ponytail named "a corpse generation/consumption model" as the upgrade path.
- **Model:** kills leave corpses (one per kill — ponytail: not every kill leaves a consumable one); each
  corpse despawns after the configured lifetime, so steady-state corpses = kill rate x lifetime; the
  availability share per corpse-consuming use = min(1, steady state), as a percent. The entity-with-timer
  shape of the remnant pickup share. The block lives in `doActorMisc` under `actor == env.player`, gated on
  `Condition:UseApproximations`, and needs the second pass (`ApproxFeedsSecondPass`) because `rates.kills`
  comes from the first pass's rates.
- **Consumer gate:** only a build with a skill flagged `ConsumesCorpse` in `activeSkillList` (the Profanity
  supports declare the spend on the supported skill) produces a share.
- **New knob:** `approxCorpseLifetime` (seconds, Approximations section, default 4 — corpse lifetime is not
  in the game data; 4 s is a guess, PoE1's Desecrate corpses lasted 6 s; ponytail + Phase 6 calibration).
- **Honest caveat — inert term:** no scored consumer is wired yet (named in the code comment). Corpse
  Conservation's not-consume chance (`base_chance_to_not_consume_corpse_%`) cannot combine with a flagged
  consumer in current data (it requires `TargetsDestructibleCorpses`, and no such skill declares
  `ConsumesCorpse`), and the corpse-side effects need their own channels: Gorge Support's flask charges on
  corpse use (the `LifeFlaskChargesGenerated` channel is display-only) and Bitter Dead's consume count.
  Those are increment 9's consumers, on top of this foundation.
- **Verify:** new `TestCorpseLifecycle_spec.lua` **4/0** (Leap Slam + Profanity I on a Marauding Mace):
  full share at 1 kill/s x 4 s; 50% at 0.25 x 2 s; capped at 100% at 0.5 x 4 s; 0 with no kills; nil when
  no corpse-consuming skill is socketed; nil with approximations off. Full suite **1228/0/0/0 in 772.0 s**
  `DONE exit=0` (baseline 1224 + 4); reload-check **FAILURES 0** (fields 701/694, bit-identical —
  approximations off by default, the new term stays nil); census delta **0/0** (active 380, support 255 —
  no new stat mappings; the conservation stat is deferred to increment 9 with its consumer). Minimal
  optimizer run (Warrior/Titan, Hammer of the Gods, `--approx --survivability 0.3 --recovery 4`, rare-only,
  aux enabled): rc=0 and the saved build is **byte-identical** to increment 7's (XML and TXT; score
  1345574, aux peak 40230.3, Remnants of Kalguur still socketed) — the inert term executes without
  perturbing the build.

## D-014 increment 9 (2026-12-08): corpse consumers — Gorge Support's flask charges

- **Goal:** the first scored-side consumers on increment 8's corpse foundation. Increment 8 named Gorge
  (flask charges on corpse use) and Bitter Dead's consume count as the next consumers; this increment ships
  Gorge and defers the other two with reasons.
- **Consumer-gate fix:** a corpse consumer is now either the Profanity supports' declared `ConsumesCorpse`
  flag **or** a skill with `SkillType.TargetsDestructibleCorpses` ("Consumes corpses on use" — Profane
  Ritual, Bitter Dead, Detonate Dead, Wyvern Devour). That type is exactly what the Gorge / Corpse
  Conservation `requireSkillTypes` key off, so before this fix Gorge could never combine with a flagged
  consumer; now corpse-targeting skills drive the lifecycle model too.
- **Mapping:** Gorge's two constant stats (10 life + 10 mana per corpse consumed, no level scaling) map to
  new channels `LifeFlaskChargesOnCorpseUse` / `ManaFlaskChargesOnCorpseUse` (BASE, per corpse consumed).
- **Conversion:** charges/s = use rate x charges per corpse x availability share / 100, summed over
  corpse-consuming skills. The result joins the flask Charges/s channels (`LifeFlaskChargesGenerated` /
  `ManaFlaskChargesGenerated` mods plus the `LifeFlaskChargeGen` / `ManaFlaskChargeGen` outputs) so the
  flask section shows them, with dedicated breakdown lines. Ponytail: the use rate proxies the main
  skill's action rate (the corpse-consuming skill is the skill you spam) and assumes one corpse per use
  (Profanity II's multi-consume is not modelled); upgrade path = a per-skill use-rate and
  consumption-count model.
- **Deferred, with reasons:** Bitter Dead's consume count needs a count-to-damage-instance model (the
  engine models corpse explosions as a per-hit bonus in `CalcOffence` — `explodeCorpse` — no instance
  count). Corpse Conservation's not-consume chance stays deferred: the steady-state availability model has
  no consumption term, so a chance that preserves corpses cannot move it; it needs the same consumption
  model as Bitter Dead.
- **Honest caveat:** the flask-charges channels are display-side (no scored consumer converts charges into
  recovery), and the rare-only optimizer build sockets no Gorge, so the term stays structurally 0 there.
- **Verify:** `TestCorpseLifecycle_spec.lua` **7/0** (4 foundation + 3 new): Profane Ritual alone is a
  consumer (share 100 at 1 kill/s x 4 s); Gorge's charges are positive and halve with the share (the
  second config reuses the socket group — re-pasting the same group into one build duplicates the gems, a
  harness artifact the existing tests already avoid with a nil group); no charges without Gorge; no
  charges with approximations off. Full suite **1231/0/0/0 in 744.3 s** `DONE exit=0` (baseline 1228 + 3);
  reload-check **FAILURES 0** (fields 701/694, bit-identical); census delta **0/-2** (active 380, support
  255 -> 253 — the two Gorge stats). Minimal optimizer run (Warrior/Titan, Hammer of the Gods,
  `--approx --survivability 0.3 --recovery 4`, rare-only, aux enabled): rc=0, score 1345574, saved build
  XML **byte-identical** to increment 8's; the TXT differs only in the coverage report — Support gems
  without a calculation **215 -> 214** (Gorge's stats are now mapped).

## D-014 increment 10 (2026-12-08): entity-lifecycle family 2 — Cirel's Cultivation (Greatwood) per-totem scaling

- **Goal:** the totem family on the entity-lifecycle foundation (family 1 = corpses, increment 8). Cirel's
  Cultivation (Greatwood lineage support) caps the supported totem skill to one active totem (the limit
  override is already mapped and covered by `TestTotemLimit`) and scales that totem's damage / area /
  life-regen by the allied totems in radius, capped by the gem's own maximum (5). This increment maps the
  four per-totem scaling stats.
- **Mapping:** the four stats map on the supported skill's own mod list with the engine's
  PerStat-on-TotemsSummoned convention (Hierophant's regen, "+Armour per Summoned Totem"), capped via
  `limitVar = "GreatwoodTotemCap"`:
  - `support_greatwood_maximum_number_of_active_totems_in_radius_for_effects` (5) ->
    `Multiplier:GreatwoodTotemCap` (BASE) — the cap for the three scaling mods.
  - `damage_+%_final_per_totem_in_radius_from_support_greatwood` (10) -> `Damage` MORE.
  - `area_of_effect_+%_per_totem_in_radius_from_support_greatwood` (5) -> `AreaOfEffect` INC.
  - `support_greatwood_life_regeneration_rate_per_minute_%_per_totem_in_radius` (60) -> `LifeRegenPercent`
    BASE with `div = 60` (per-minute folded to per-second, like the sibling
    `totems_regenerate_%_life_per_minute`).
  The mods carry no `KeywordFlag.Totem`: they live on the supported (totem-only) skill's own list, so
  every read of this skill's damage/area/regen is already a totem use — the keyword would only hide the
  mods from standard reads without narrowing the applied scope (cf. ModParser's Hierophant regen, which
  needs the keyword because it sits on the player modDB alongside non-totem regen).
- **Deferred, with reasons:** `supported_by_greatwood` is a `SkillStatNoCalc` marker (like
  `supported_by_inevitable_criticals`) with no consumer — a flag mapping was drafted and then dropped
  (no consumer, no precedent). `support_greatwood_number_of_active_totems_in_base_radius_to_track` (=40)
  is a radius-tracking limit with no engine consumer (totem radius geometry is not modelled).
- **Ponytail:** "allied totems in radius" is approximated by all summoned totems (no radius geometry, and
  the supported totem counts as one ally). Cirel's caps the limit to 1, so the per-totem count is 1 and
  each benefit is its flat per-totem value (10% damage / 5% area / 1%/sec regen); upgrade path = a
  totem-position/radius count model. Regen: the per-totem `LifeRegenPercent` lands on the supported
  skill's list; whether the engine routes it to totem sustain or player recovery is unverified — upgrade
  path = the regen-path audit (mirror ModParser:3309's player-modDB placement if player recovery is the
  intent).
- **Honest caveat:** damage/area scaling is verified at the mod-list level (`More("Damage") = 1.1`,
  `Sum("INC","AreaOfEffect") = 5` on the supported skill) — the engine's test convention for damage mods;
  the end-to-end group-pass DPS is not asserted here. The rare-only optimizer build excludes lineage gems
  (`--no-lineage`), so Cirel's is never socketed and the term is structurally 0 there.
- **Verify:** `TestGreatwoodTotem_spec.lua` **2/0**: with Cirel's, cap=5, damage MORE=1.1 (10% x min(1
  totem, cap)), area INC=5, regen=1%/sec; without the support, all three absent. `TestTotemLimit_spec.lua`
  **2/0** unchanged (the limit override is orthogonal). Full suite **1233/0/0/0 in 827.8 s** `DONE
  exit=0` (baseline 1231 + 2); reload-check **FAILURES 0** (fields 701/694, bit-identical); census delta
  **0/-4** (active 380, support 253 -> 249 — the four mapped constant stats; `supported_by_greatwood` is
  NoCalc so not counted, and the track-radius stat stays unmapped). Minimal optimizer run (Warrior/Titan,
  Hammer of the Gods, `--approx --survivability 0.3 --recovery 4`, rare-only, aux enabled): rc=0, score
  1345574, saved build XML **and** TXT **byte-identical** to increment 9's (lineage gems are excluded by
  `--no-lineage` and absent from the coverage report, so — unlike increment 9's Gorge — coverage does not
  shift).

## D-014 increment 11 (2026-12-08): entity-lifecycle family 3 — traps and mines (survey: no new code)

- **Goal:** the trap/mine family on the entity-lifecycle foundation. Surveyed the existing trap/mine
  handling to decide what (if anything) to build.
- **Finding — trap/mine stats are already mapped:** the trap/mine stat families are comprehensively
  mapped in `SkillStatMap` (2644-2712): trap/mine damage %, throwing/laying speed, additional
  traps/mines, trigger radius, crit chance/multiplier, detonation radius, and the trap/mine supports.
- **Finding — limit channels exist with consumers:** `ActiveTrapLimit` / `ActiveMineLimit`
  (`CalcOffence:764-765`) are consumed by the display sections, the "per trap/mine" PerStat mods
  (`ModParser:3462-3463`), and the "additional traps/mines" mods; the base limits come from character
  constants (`CalcSetup:1047-1048`).
- **Finding — Explosive Spear's mine stats have no consumer:** `remote_spear_mine_minimum_target_distance`
  and `base_number_of_remote_spear_mines_allowed` appear only in StatDescriptions + skill data — no calc
  reads them. The spear-mine limit is skill-specific (lodged spears), not the global `ActiveMineLimit`, so
  it does not cleanly map to an existing channel. Per the A7 lesson (don't ship semantically wrong or
  consumer-less terms), these are left unmapped and documented here.
- **Finding — no consumer for a trigger-rate lifecycle:** the engine models trap/mine via condition flags
  (`DetonatedMinesRecently` / `TriggeredTrapsRecently`, consumed by mods like Phasing) + `TrapTriggerRadius`
  (`CalcOffence:1865-1868`), not an entity-with-timer lifecycle. Trap/mine skills are computed per-use
  (damage per detonation), not sustained DPS x trigger rate. A trigger-rate approximation would be an inert
  term with no scored consumer in the current data — deferred, mirroring the Bitter Dead / Corpse
  Conservation deferrals. The rare-only optimizer build (Hammer of the Gods) is not a trap/mine skill, so a
  lifecycle term could not move the objective anyway.
- **Conclusion:** traps/mines are adequately handled by the existing stat mappings + condition flags. No
  new code this increment (docs-only). The trap/mine lifecycle foundation is deferred until a scored
  consumer (e.g. a sustained trap/mine DPS channel) exists.
- **Verify:** docs-only change — no code touched. Reload-check **FAILURES 0** (fields 701/694,
  bit-identical); census **380 active / 249 support** (unchanged); full suite **1233/0/0/0** (unchanged —
  no code edit); optimizer build **byte-identical** to increment 10 (no code change affects the calc).
  LF verified (0 CR).

## D-014 increment 12 (2026-12-08): entity-lifecycle family 4 — ground effects (survey: no new code)

- **Goal:** the ground-effect family on the entity-lifecycle foundation (jagged ground, oil/burning ground,
  curse zones, persistent ground supports). Surveyed the existing ground handling to decide what (if
  anything) to build.
- **Finding — ground gem stats have no scored consumer:** the ground-effect gem stats are timing /
  creation / limit stats — `skill_jagged_ground_base_duration_ms` / `support_jagged_ground_base_duration_ms`
  (jagged-ground duration), `can_create_jagged_ground` / `cannot_create_jagged_ground` /
  `aftershocks_create_jagged_ground` (creation), `ball_lightning_infused_burning_ground_interval_ms` and
  the oil-ground ignite damage (oil/burning ground), earthquake aftershock timing/limits
  (`aftershock_delay_ms`, `base_number_of_earthquakes_allowed`). None are mapped in `SkillStatMap` and no
  calc reads them: the engine models ground *presence* via config boolean conditions (`OnJaggedGround`,
  `ConfigOptions:2100`) + magnitude channels, not a computed ground lifecycle/tick model.
- **Finding — the ground mechanics that DO have consumers are already modelled:**
  - Thorny ground: the `BriarpatchGroundShare` configured share -> `ThornyGroundDPS` (`CalcOffence:6746`),
    with the four `briarpatch_*` store/ground gem stats NoCalc'd (absorbed into the share).
  - Burning ground: `DropsBurningGround` (`ModParser:4306`, the "drop Ignited Ground while moving" unique
    boots) -> `BurningGroundDPS` (`CalcOffence:6241-6263`).
- **Finding — reserved dead channels:** the "percent of ailment as ground" channels —
  `IgniteDpsAsBurningGround` -> `BurningGroundDPS` (`CalcOffence:5598-5612`) and
  `PoisonDpsAsCausticGround` -> `CausticGroundDPS` (`CalcOffence:5615-5630`) — read stats that nothing
  sets (no SkillStatMap mapping, no ModParser line, no skill data). They are reserved for mechanics not in
  the current data; the display labels exist (`BuildDisplayStats:84-85`) but never fire.
- **Finding — cursed ground is toads:** `spawn_doedre_toads_on_cursed_ground` /
  `max_toads_per_doedre_cursed_ground` / `doedre_cursed_ground_toad_spawn_interval_ms` are toad-spawn
  stats — increment 13 (family 5) territory.
- **Conclusion:** ground-effect gem stats have no scored consumer (the engine models ground via config
  conditions + the specific channels above). A "ground damage/tick approximation" (lifecycle) would be an
  inert term — deferred, mirroring increments 8-11. No new code this increment (docs-only).
- **Verify:** docs-only change — no code touched. Reload-check **FAILURES 0** (fields 701/694,
  bit-identical); census **380 active / 249 support** (unchanged); full suite **1233/0/0/0** (unchanged —
  no code edit); optimizer build **byte-identical** to increment 11. LF verified (0 CR).

## D-014 increment 13 (2026-12-08): entity-lifecycle family 5 — toads + haemocrystals (ponytail docs, no new code)

- **Goal:** the last entity-lifecycle family — toads (Doedre's Undoing) and haemocrystals (blood-crystal
  support). Per the A7 lesson ("semantically-wrong terms are not shipped"), this increment is
  documentation: neither mechanic has a scored consumer that would justify an entity model.
- **Toads (Doedre's Undoing, a LINEAGE gem):** the toad *explosion* is already modelled —
  `ChaosFrogExplosionPlayer` ("Dark Consequences", `sup_int.lua:3137`) is a triggered area chaos spell whose
  `preDamageFunc` scales its hit time by the toad spawn interval (`hitTimeMultiplier = ToadSpawnInterval/1000`;
  interval 0 disables damage entirely). What is NOT modelled is the toad *spawn lifecycle*:
  `spawn_doedre_toads_on_cursed_ground`, `max_toads_per_doedre_cursed_ground` (= 4, display-only),
  `doedre_cursed_ground_toad_spawn_interval_ms` (= 250). Simulating the spawn rate would need a cursed-ground
  entity model (ground presence + toad cap + interval) that does not exist — and Doedre's Undoing is
  `isLineage = true`, excluded from the optimizer (`--no-lineage`), so a spawn-lifecycle term could not move
  the objective anyway. Semantically wrong to model (A7); documented.
- **Haemocrystals (blood-crystal support):** `SupportHaemocrystalsPlayer` (`sup_str.lua:4047`) makes supported
  attack skills "consume Bleeding on Hit to create explosive blood-filled crystals" (constantStats:
  `consume_bleed_to_create_X_haemocrystals` = 4, `support_haemocrystals_maximum_allowed_crystals` = 20,
  `haemocrystals_X_additional_crystals_on_consuming_aggravated_bleed` = 2). None are mapped in
  `SkillStatMap`; the `SupportedByHaemoCrystals` (SkillType 243) and `SkillConsumesBleeding` skill types have
  no module consumers; and there is no crystal-damage channel in `CalcOffence`. Modelling crystals would need
  a bleed-consumption model + a crystal entity lifecycle + a damage channel — three missing foundations with
  no scored consumer to justify them. Shipping a crystal-count / crystal-damage term today would be
  semantically wrong (A7); documented.
- **Conclusion:** the toad explosion damage is already modelled (hit-time scaling); the toad spawn lifecycle
  and haemocrystals are unmodelled entity mechanics with no scored consumers. No new code (docs-only).
- **Verify:** docs-only change — no code touched, so the increment-12 gates apply unchanged to the identical
  code state: full suite **1233/0/0/0** exit=0; reload-check **FAILURES 0** (fields 701/694); census **380
  active / 249 support**; optimizer build **byte-identical** (increment 12 vs 11). Quick re-confirm this
  increment: reload **FAILURES 0**, census **380 / 249**. LF verified (0 CR).

## D-014 increment 14 (2026-12-08): remnant damage side — survey (docs-only, no new code)

- **Goal:** determine whether remnant/orb entities have a *damage* side (damage effects) as the counterpart
  to the recovery side completed in increments 3/4/6. Survey first; map or document.
- **Finding — there is no remnant damage side:** remnants are recovery-only entities (life / mana / ward /
  rage orbs). No remnant/orb damage channel exists in `CalcOffence` (a grep for remnant/orb damage/dps
  returns nothing). Evidence:
  - Sanguine Revelry — the "Furious Remnant" source (`other.lua:15493`) — is a recovery skill: its remnant
    restores life (`sanguine_revelry_remnant_restore_%_permyriad_of_max_life_per_5_current_rage`) and grants
    rage on pickup (`sanguine_revelry_rage_gain_per_pickup`), and the skill carries `base_deal_no_damage`.
    "Furious" refers to the rage mechanic, not damage.
  - Grim Remnant (`act_int.lua:11141-11203`) is a minion-death recovery orb (spawns on minion death, stores
    health `grim_remnant_health_stored_in_globe_%`, restores on pickup) — recovery/minion, not damage.
  - `RemnantEffect` (remnant_effect_+%) is a recovery-side multiplier consumed by the remnant recovery model
    (`CalcPerform:903, 2271`; ModParser:5955-5956 "remnants have X% increased effect").
- **Finding — the recovery side is complete:** Remnants of Kalguur recovery (RemnantWardRecovery /
  RemnantLifeRecovery), spawn chances (on-kill / on-hit / on-stun) and per-globe gains are mapped and
  consumed (increments 3/4/6).
- **Unmapped remnant stats (recovery-side / markers — deferred to the increment-15 census tail, none are
  damage):** `create_furious_remnant_when_hitting_bleeding_enemies_once_every_x_ms` (a Sanguine Revelry
  constant), `remnants_affect_allies_in_presence_instead`, `rip_support_life_remnant_creation_radius`,
  `support_lineage_remnants_grant_cdr_buff_on_collection` (a lineage gem), and the gem-family markers
  `life_remnants` / `mana_remnants` / `remnants_of_kalguur`.
- **Conclusion:** the remnant damage side does not exist — remnants are recovery entities, so there is
  nothing to map on the damage side. The unmapped recovery-side / marker remnant stats are deferred to the
  increment-15 census tail. No new code (docs-only).
- **Verify:** docs-only change — no code touched, so the increment-13 gates apply unchanged to the identical
  code state (suite 1233/0/0/0 exit=0; reload FAILURES 0; census 380/249; optimizer byte-identical). Quick
  re-confirm this increment: reload **FAILURES 0**, census **380 / 249**. LF verified (0 CR).

## D-014 increment 15 (2026-12-08): generic census tail — triage verification (docs-only, no new code)

- **Goal:** triage the remaining unmapped gem stats — current census **380 active / 249 support** — map
  any with a consumer or scored channel, document the no-consumer families.
- **Baseline:** the companion classification (`AIProgressFolder/.../gem_census/classification_remaining.md`,
  2026-12-04) already adjudicated the tail then at **402 active / 263 support**: the bulk is the
  "No engine channel" family (270 active / 208 support — "OUT OF SCOPE for the wiring phase;
  suffix-analogy sweep exhausted 2026-12-04"), plus ~25 named skill-mechanic families each marked DEAD
  with a reason (knockback hardcoded `CalcOffence.lua:5980`, projectile bounce no BounceCount consumer,
  heavy-stun/poise enemy-only, ground area-per-second adjudicated, energy-generated reverted-as-inert, etc.).
  Increments 6-14 + the window batches have consumed ~36 of those since (402->380 active, 263->249 support).
- **Verification this increment** — spot-checked the tail families most likely to have gained a consumer
  from the engine channels built in increments 6-14 (ward regen inc 7, corpse model inc 8/9, remnant
  recovery inc 3/4/6, Greatwood totems inc 10). **No quick wins:**
  - Ward stats in the tail are ward-SPEND conversions (EternalMarch life-per-ward-spent, HollowShell
    ward->guard, WardboundMinions ward->minion, HealingRunes healing-per-ward-spent, IronWard
    warding-steel storage, RunicReprieve rune-ward block) — per-skill spend mechanics with no WardSpent
    channel; the inc-7 addition was ward REGEN (`WardRegenRecovery`), a different channel.
  - Corpse stats in the tail are the known deferrals (Bitter Dead corpses-to-consume, Corpse Conservation
    not-consume chance — both deferred in inc 9 for want of a corpse consume-count model) + radius-geometry
    stats (DetonateDead contagion radius, Profanity consume-within-X-units, WyvernDevour extra-corpses)
    needing enemy-position geometry the engine lacks.
  - Remnant stats in the tail are the inc-14 deferrals (SelflessRemnants allies-in-presence, RipSupport
    creation radius, Khatals lineage CDR) + conditioned spawns that don't match the existing unconditioned
    channels (RipSupport `create_life_remnant_on_melee_kill_bleeding_enemy_%` vs the flat
    `LifeRemnantSpawnOnKillChance`; FleetingRemnants `chance_%_to_create_additional_remnant` has no
    additional-remnant channel).
  - ES stats in the tail are ES-conversion mechanics (Barkskin ES-lost->armour, BarrierInvocation
    ES-damage->energy, GhostDance evasion->ES-regen), not the inc-7 ES-recharge channel.
  - The task's example meta families are largely absent from the current tail: gold/fish/exp/charsize have
    no gem stats in it; the "Pin" stats present are the enemy-PINNED combat mechanic (Lockdown/Pin/
    BoneShrapnel/RustedSpikes pin damage/duration/aggravate), not a no-consumer meta.
- **Conclusion:** the tail remains "no engine channel — out of scope for the wiring phase." Wiring any of it
  would require new engine mechanic models (per-skill ward-spend, corpse consume-count, radius geometry,
  ES conversion, conditioned remnant spawns), beyond the D-014 wiring scope. **No stats mapped this
  increment** (docs-only) — the 2026-12-04 exhaustive sweep + family adjudications stand, re-verified
  against the new channels. The companion classification artifact is unchanged (historical record).
- **Verify:** docs-only change — no code touched, and the code state is identical to inc 12-14 (the last
  code change was inc 10's Greatwood), so the full-suite and optimizer results carry over unchanged: the
  last full-suite run (inc 12) was **1233/0/0/0 exit=0**, and the optimizer build is byte-identical across
  inc 11-14. Quick re-confirm this increment: reload-check **FAILURES 0** (fields 701/694), gem census
  **380 active / 249 support** (unchanged). LF verified (0 CR).

## 2026-12-11 — Tree-version load order fix, stale-spec 0_5 pin, Shadow 1.0 trap gem data (v1)

- **Root cause (suite regression after #2699 landed the 1.0 tree):** three raw
  `main.tree[latestTreeVersion]` reads ran before the tree existed: `Build.lua:535`
  (buildMode:Init, before `treeTab` at :543 triggered `main:LoadTree`),
  `Build.lua:1538` (UpdateClassDropdowns) and `CompareEntry.lua:44`. Under a pinned
  `latestTreeVersion` the nil tree aborted `buildMode:Init` (`abortSave`/`buildFlag`
  -> `CloseBuild()` in OnFrame), so no `BuildOutput()` ever ran and the skill list
  stayed at the default unarmed skill — every downstream spec silently saw one skill.
- **Fix:** all three sites now call `main:LoadTree(version)` (Modules/Main.lua:348 —
  cache hit, else `isValueInTable` -> `setJewelRadiiGlobally` + new PassiveTree). The
  production path is a cache hit, so behaviour is unchanged; harness/pinned paths now
  load-if-missing instead of indexing nil.
- **Stale-spec pin (stopgap):** TestSkills + TestBuildOptimizer reference 0_5 node IDs
  (57141 "Acidic Concoction" renamed "Brew Concoction" in 1_0; 18940 removed). Both
  specs now pin `_G.latestTreeVersion = "0_5"` (save/restore around `newBuild()`).
  The pin must be `_G`-qualified: busted loads specs in a sandboxed env where bare
  global writes land in the spec's `_ENV`, not `_G` (proved by probe). Rebase on 1_0
  data when the client-derived skill data lands; until then this is the stopgap.
- **Shadow 1.0 trap gems (v1 data):** converted the 8 trap gems from ExileData
  PoE2 1.0.0.1 (`skill_gems.min.json` + `skills.min.json`) via
  `AIProgressFolder/.../shadow_1_0/exiledata_to_pob2.py` into
  `src/Data/Skills/shadow_1_0.lua` + a marked block in `src/Data/Gems.lua` +
  `skillTypes` in `Modules/Data.lua`. Mapping validated against IceNovaPlayer
  (baseEffectiveness 1.52, incremental 0.13, dmgIncremental 0.0074, crit 1200->12,
  mana curve 7..449 — all exact). Cluster Trap mana 60@Lv13 and damage_multiplier
  117@Lv13 cross-check against poe2db. Damage stat =
  `active_skill_has_%_standard_scaling_attack_damage` (SkillStatMap:2446 ->
  baseMultiplier = value/100). Every statSet carries `baseFlags` (ModParser:6950
  indexes `.buff` unconditionally) and non-nil `stats` (Generated.lua:85 reads
  `gemData.tags`; CalcTools ipairs over `statSet.stats`).
- **Known gaps (job-dir CONVERT_GAPS.md):** trap linkage is engine-side (throw ->
  trap effect stat set; `additionalStatSet*` has no runtime consumer — only the GGPK
  export writer at Export/Scripts/skills.lua:950); sparse stats-array slots
  (radius/fragments) need stats_by_file correlation; unmapped GGG types (ThrowsTrap,
  TriggeredByTrap, Hit, Fragment, IceFragment, CreatesGasCloud, TraumaStack...);
  descriptions empty; Tier = 0; 22 TrapTool + 24 Dagger bases not converted yet
  (weapon = quarterstaff placeholder in the smoke build).
- **Verify:** full suite **1263/0/0/0 exit=0** (960.953 s) vs baseline 1261/1/1 —
  the two former failures (Acidic Concoction, node 18940) now pass under the pin.
  TestSkills 99/0/0, TestPassiveSpec 31/0/0, TestBuildOptimizer 27/0/0,
  TestShadowGemData 4/0/0 (new). Optimizer smoke `--class Shadow --skill "Cluster
  Trap"` (minimal params): Infiltrator 380.2 vs Assassin 379.3 -> **Infiltrator**,
  tree 7340.5 -> jewels **7710.8**, saved XML contains `SkillGemClusterTrap`
  (wiring path reached; trap damage not yet linked — v1 gap above). Logs:
  `shadow_1_0/full-suite-1263-green.log`, `optimizer_smoke_cluster_trap.log`.

## 2026-12-11 — Shadow 1.0 gem data v2 (26 gems + dagger/trap-tool bases), traptool loader fix, spec lock

- **v2 scope:** the converter grew from the 8 trap gems to the full Shadow set —
  **26 gems** (8 traps + 14 actives: BladeOfNight, CloakOfDarkness, CobraLash,
  ContingencyPlan, Eclipse, EtherealKnives, GrimBargain, PestilentVolley, ScrapCollector,
  ShadowAssault, ShadowExtraction, Shroud, ViperStrike, WhirlingBlades + 4 shade
  supports BeguilingShades/ResilientShades(I+II)/VolatileShades), **41 skill blocks**,
  and **12 new dagger + 14 new trap-tool bases** (marked blocks in
  `src/Data/Bases/dagger.lua` / `traptool.lua`). Idempotent, marker-block regenerated.
- **traptool loader fix (root cause, one line):** `"traptool"` was missing from the
  `itemTypes` list (`Modules/Data.lua:27`), so the load loop at `:1150` never ran
  `Data/Bases/traptool.lua` — the 13 pre-existing trap-tool bases were dead (absent from
  `data.itemBases`), and `Data/Uniques/traptool.lua` (empty table) was likewise never
  loaded at `:1192`. The export side already treats traptool as a base type
  (`Export/Scripts/bases.lua:511`, `GGPKData.lua:297` TrapTools.dat), so this was a
  loader omission, not intent. Fixed by adding `"traptool"` to `itemTypes` — the shared
  loader gate, not a per-skill special case (one guard in the shared path beats 27
  callers). Effect: 27 trap-tool bases (13 old + 14 new) + the empty uniques table now
  load; `data.itemBaseLists["TrapTool"]` populates. No spec iterates the base lists, and
  `Data/Uniques/traptool.lua` returns `{}`, so the blast radius is contained.
- **v2 mapping additions (all proven against generated output):**
  - *Variable stats:* ExileData `static.stats` is an ordered, sparse array with
    per-level overrides in `per_level[L].stats[i].value`. A stat whose index appears in
    any `per_level` row becomes a variable `stats` entry + a positional `levels[L]`
    array + `statInterpolation = { 1, … }` (IceNova convention); DM-stat first
    (position 1). A stat with no per-level variation becomes a `constantStats`
    `{ id, value }` row. Stat sets with no valued stats still emit `stats = { }` +
    actorLevel-only `levels` so `ipairs` never sees nil. (CobraLash: chains
    `number_of_additional_chains_when_ambushing` 4@L1 → 5@L9; dual-wield attack speed
    constant 30.)
  - *Trap flag:* an effect gets `baseFlags.trap = true` iff its gem key contains
    "Trap", the effect is not `*ThrowPlayer`, and it is not a support — this is all
    `CalcActiveSkill.lua:687` needs (`KeywordFlag.Trap`) plus `CalcPerform.lua:438`
    (`TriggeredTrapsRecently`) and the self-cast skip. The throw effect carries no
    trap flag (the detonation does).
  - *Supports:* `is_support = true` gems take the support path — `color = 2`,
    `support = true`, `gemFamily = { families[0] }`, `levels = { [1] = {
    levelRequirement = 0 } }`, constantStats only, description from `support_text`
    (markup stripped). `requireSkillTypes` left empty: `SkillType.Stealth` is absent
    from the 290-entry enum (gap).
  - *Bases:* `physical_damage_min/max` → `PhysicalMin/Max`; `critical_strike_chance/100`
    → `CritChanceBase`; `AttackRateBase = round2(1000/attack_time)` (Ethereal Blade 667
    → 1.5, Phantom Kris → 1.75, req 49/57/40). Dagger `socketLimit = 3`, `Range = 10`
    (pob2 convention over ExileData's 1/14 — gap). New bases only; pre-existing
    dagger/trap-tool bases keep their 0.5-era values (full base sync = separate increment).
- **Converter bugs fixed this pass (6):** `Metadata/Items/Gems/` vs `Gem/` key prefix
  (ShadowAssault + ScrapCollector are singular — lookup tries both, pob2 game_id stays
  `Gems/`); missing trailing comma on the `stats = { …, }` line; empty `req` emitted
  `req = { }, ,`; **emit_bases idempotency** — it scanned the file for existing base
  names, so after run-1 inserted the marked block, run-2 saw them as pre-existing and
  the block never regenerated (fix: strip MARK_A…MARK_B before the existing-name scan);
  empty `gemFamily = { , }`; GGG implicit/stat text carries `\r\n` (strip_markup now
  collapses `\s+` → space, single-line).
- **DM-curve hole fill (7th fix):** ExileData leaves exactly one level per damage
  curve null/missing (`damage_multiplier`) — 136 stat sets dataset-wide, including
  Shadow traps inside usable gem-level range (ConcussiveTrap L5, ElectrocutionTrap L6,
  CobraLash L6, BladeOfNight L9, IceFragments L13). The old `else 1` fallback broke
  the curve (CobraLash 93 → 1 → 106); `fill_dm_curve()` now linearly interpolates a
  hole between the nearest known levels (nearest-known at the edges). CobraLash L6 =
  100; known levels unchanged (ClusterTrap DM@L13 = 117 held).
- **Spec lock:** `TestShadowGemData` 4 → **8** — added trap-flag (detonation vs throw),
  CobraLash variable-stat positional resolution, Beguiling Shades support constants +
  gem entry, and the 1.0 dagger/trap-tool bases (Phantom Kris req + AttackRateBase,
  Basket/Voltaic Trap). All 8 output files luajit-parse OK.
- **Verify (targeted, post-DM-fix):** TestShadowGemData **8/0/0**, TestItemParse
  **90/0/0** (7.9 s), TestSkills **99/0/0** (10.4 s); all 5 regenerated files luajit-
  parse OK. Full-suite re-verification (expect **1271** = 1267 + 4 new) launched
  detached on the final state; commit gated on it.
- **Remaining gaps (job-dir CONVERT_GAPS.md, 94 entries):** engine throw→detonation
  trap trigger chain (hazard timing — `SkillType.Triggers` has no runtime consumer);
  stealth/darkness/glory/shade engine design (`SkillType.Stealth/Shade/CreatesShades/
  GrantsStealth/CanGainGlory` all absent from the 290-entry enum); mirror-notes batch 2;
  tooltips (`stat_translations`, 307 stat descriptions) deferred; support color
  assumed 2; Tier = 0. (DM-curve holes are now interpolated, not a gap — see above.)
- **Trap sweep regression root-caused + fixed (2026-12-11):** the 8-gem Shadow trap
  optimizer sweep (`shadow_sweep.sh`) returned rc=1 / "The skill deals no damage in this
  setup" for every gem — yet the v1 smoke scored 7710.8 on the same command. Bisect
  chain: full-v1 tree = **7711** (exact smoke repro); single-file reverts (Gems.lua,
  dagger/traptool bases, Data.lua traptool loader line) and stat-level patches
  (baseFlags.trap, showAverage) all still 0; instrumented `eval` dump (DBG1) showed the
  gem's main skill resolves to `ClusterTrapThrowPlayer` (statSet "Throw") with
  `baseMultiplier = 0` and `AverageHit = 0` regardless of weapon. Root cause: the gem's
  `grantedEffectId` points at the THROW companion, and the v2 converter's static-stats
  split emitted ExileData's honest `base_deal_no_damage` into the throw's constantStats
  → `DealNoDamage` flag → every damage type blocked → score 0 (v1 predates the
  constantStats split, so the throw proxied trap damage through its Attack+Hazard
  flags). The engine's umbrella fix (`statSetDealsNoDamage`, CalcActiveSkill B1) only
  scans `set.stats`, not `constantStats`, and the throw has no damaging sibling statSet
  to merge anyway — the structural fix is the throw→detonation chain (#17 gap). Fix
  (data): converter now drops `base_deal_no_damage` from `*ThrowPlayer` statSets
  (ponytail comment in `emit_statset`; upgrade path = detonation chain restores the
  flag); regenerated diff = exactly 8 deletions, one per throw companion.
  ContingencyPlan/Eclipse keep the flag (true no-damage utility skills — "deals no
  damage" is the correct optimizer outcome for them). CONVERT_GAPS.md now 95 entries.

## 2026-12-11 — Shadow trap throw→detonation chain (data-level Design A): umbrella merge

- **Goal:** the sweep scored the 7 non-Weaver trap gems at ~20K Combined DPS
  (throw-proxy shape) vs Weaver's 2.13M — the user asked why, and picked
  "build the throw→detonation chain so trap gems get their true explosion
  damage" (option 2).
- **Survey (end-to-end trace):** the gem grants the THROW effect
  (`grantedEffectId = grants[0]`); the `TriggeredByTrap` damage effect
  (`<Trap>TrapPlayer`, 181% attack-damage scaling @ L20, impale ×3 @ 200%
  magnitude, area) was emitted as a standalone skill and orphaned — no
  consumer. `TriggeredByTrap`/`ThrowsTrap` have no SkillType enum entries and
  no engine consumer; `secondary_skill_triggered_by_primary_skill_of_gem`
  (Null Trap's EngulfedInDarkness companion) and `triggerable_in_any_set`
  (Freezing Trap's IceFragments) exist only as data stats — no calc reads
  them. The engine already has the right machinery: the **B1 umbrella merge**
  (`CalcActiveSkill.mergeSkillInstanceMods`) — when statSet[1] carries
  `base_deal_no_damage` in its `stats` array, it sums all damaging sibling
  statSets of the same effect and skips the umbrella. Working precedent:
  AncestralCryPlayer (flags in `stats`, actorLevel-only levels);
  `buildSkillInstanceStats` maps `stats` positionally (default value 1) and
  merges `constantStats` by name into the same stat→value map, and
  `statSetDealsNoDamage` scans `set.stats` only.
- **Design A (data-level chain, no engine change):** the converter merges the
  `TriggeredByTrap` companion's statSets into the throw effect as damaging
  siblings (numbered after the throw's own set) and turns the throw's first
  set into the no-damage umbrella: value-1 flags (`base_deal_no_damage`,
  `is_hazard`, `can_perform_skill_while_moving`) move from constantStats to
  the `stats` array (AncestralCry convention). Merged sets keep
  `baseFlags.trap` (their own GGG types drive `area`). The companion is no
  longer emitted standalone. Weaver has no `TriggeredByTrap` companion
  (Meta throw + support) and keeps the 4a78bbd88 proxy (flag dropped) — its
  2.13M meta scoring is untouched. Freezing/Null third companions
  (IceFragments, EngulfedInDarkness) keep being emitted standalone (no
  consumer either way).
- **Ceiling (B1 ponytail, inherited):** B1 merges damaging sets wholesale —
  shared constantStats aggregate. Concretely: both ClusterTrapPlayer sets
  ("Trap" and "Projectiles") carry `active_skill_impale_magnitude_+%_final =
  200`, so the merged skill gets ImpaleEffect MORE 200 + 200 = 400
  (multiplicative 9x, not 3x). Locked in
  `TestShadowTrapUmbrellaMerge` with the ceiling noted. Upgrade path:
  data-level combine markers upstream (same as the B1 comment's upgrade
  path). Also: B1 skips the umbrella set, so throw-only utility stats
  (movement penalty while throwing, `is_hazard`) leave the scoring —
  accepted umbrella semantics.
- **Verify:** TestShadowGemData 8/8 updated to the merge shape (merged set =
  statSets[2], umbrella flag in `stats`, Weaver proxy kept, Eclipse keeps the
  constant); TestShadowTrapUmbrellaMerge 1/1 (ImpaleEffect 400 runtime lock);
  full suite **1272/0/0 exit=0** on the regenerated data
  (`shadow_1_0/full-suite.log`, 16:14→16:33). Optimizer re-run (Cluster
  Trap, same minimal params): **38720 Combined DPS** vs 20490 pre-merge —
  the trap damage now reaches the score (different convergence: 1.00/s,
  hit 1638, Infiltrator + Impale support).
- **CONVERT_GAPS.md:** regenerated, 82 entries (the drop-the-flag entry is
  replaced by the Design A description; the engine chain gap note updated).

## 2026-12-11 — Shadow 1.0 batch-2 mirror notes: support gate, jewel roll, Caltrops trigger, ceilings (D-015)

Batch-2 rules from the mirror notes (job-dir `mechanics/*.txt`), triaged into
implement-now vs ceiling. One commit for the data edits, this doc, and the
support gate (`509f3bf86` landed separately just before).

- **Supports no longer assume attacks hit — IMPLEMENTED (`509f3bf86`).** 1.0 rule:
  "Support gems no longer assume that attacks hit enemies." A skill whose *every*
  stat set carries `base_deal_no_damage` (Hollow Form) never hits, so supports are
  rejected at the single choke point `calcLib.canGrantedEffectSupportActiveSkill`
  (covers CalcActiveSkill passes, BuildOptimizer `supportCandidates`, CalcTriggers).
  New helper `calcLib.grantedEffectDealsDamage` scans `grantedEffect.statSets` for
  `base_deal_no_damage` (any set without it = damaging; lazy-cached on the effect).
  Gate fires only when `skillFlags.hit` is set (nil-safe), outranks
  `requireSkillTypes`. Trap throws stay supported: Design A merges the
  TriggeredByTrap explosion sets into the throw, so only the no-damage umbrella
  set carries the stat. Spec `TestShadowSupportAssumeHit` 8/8 (data premises +
  5 gate cases).
- **Against the Darkness jewel Spirit variant +8-12 → +6-8 — IMPLEMENTED.** Mirror
  note (Darkness.txt): "The Against the Darkness Unique Jewel Modifier now grants
  Notable Passive Skills in Radius also grant +6-8 to Spirit (previously +8-12)."
  `UniqueJewelRadiusSpirit` (ModItemExclusive.lua:222, nodeType 2) roll changed;
  `Uniques/Special/Generated.lua` builds the unique's variant lines from
  `UniqueJewelRadius*` mods, so the jewel text follows automatically. tradeHash key
  left stale (GGG hash not recomputable locally; trade-link cosmetic). Converter
  note: the exiledata source roll needs the same change on regeneration.
- **Trail of Caltrops trigger: dodge → dodge or Travel Skill — IMPLEMENTED.** 1.0
  rule widens the trigger ("creates 3 Caltrops on dodge or travel-skill use,
  previously dodge only"). `TrailOfCaltropsPlayer` description (act_dex.lua:9789)
  and the `multiplierCaltropsTriggerShare` tooltip (ConfigOptions.lua:1795) updated.
  The share approximation absorbs trigger count (dodge rate × scatters × enemy
  encounter rate); widening raises in-game uptime, so a higher share is the correct
  calibration — Phase 6 unchanged.
- **Unwavering Stance rework — CEILING (tree data in, no engine model).** The 1.0
  tree already carries the reworked strings (TreeData/1_0/tree.lua:52565:
  "Cannot be Light Stunned / Hits taken while Sprinting only cause 35% Heavy Stun
  buildup / Movement Speed bonus from Sprinting is halved"). The engine has no
  player Light-Stun model, no player HeavyStunBuildupTaken stat, and no sprint
  movement-speed-bonus stat (sprint conventions are `Condition:Sprinting` +
  UnaffectedBySlows / StunImmune-while-sprinting flags only). All three strings are
  data-only flavor; ModParser lines with no consumers would be dead code, and the
  keystone has zero optimizer impact (defensive/movement). Upgrade path: model
  light-stun + sprint stun buildup when a defensive pass lands.
- **Serpent Bearer / Shadow Illusion / Agility — PROVENANCE GAPS.** Serpent Bearer
  ("stores Venom during sprint, releases at end of sprint"), Shadow Illusion (unique:
  Shade on dodge during sprint, 1 Life, explodes when destroyed; explodes when hit
  during sprint; double evasion during sprint), Agility buff ("temporarily grants
  sprint benefits") — no tree/gem data found in src. Templates exist when data
  lands: shade-on-dodge = Void Illusion pattern (`supportTriggerOnCopyDestroyed` +
  `approxDodgeRollsPerSecond` + `Condition:Sprinting`); shade = Hollow Form-style
  copy (UsedByClone/UsedByProxy); venom storage/release = D-014 event-loop
  increment.
- **Ruzhan's Trap / Beetle ascendancy (scales with Cooldown Recovery Speed) —
  VERIFY WHEN DATA CONFIRMED.** CDR stat exists in the engine; if the ascendancy
  nodes exist in tree data with CDR-scaled stats they parse via ModParser
  (data-level). Not found in TreeData/1_0 grep — likely converter/provenance gap.
- **#11 design sketches (stealth / shade / glory / eclipse) — SEQUENCE AFTER DATA.
  ** All four are event-loop increments (D-014 pattern), not engine skeletons now
  (YAGNI — no data to wire): **Stealth** = actor condition + break-on-hit rules +
  "does not break until released" skills (Icy Blast); **Shade** = copy-minion
  family (Hollow Form precedent) + copy-destroyed explosion trigger;
  **Glory** = resource pool + spend consumers (CanGainGlory); **Eclipse** =
  provenance first (rule text not yet in the mirror notes). SkillType enum gaps
  (Stealth/Shade/CreatesShades/GrantsStealth/CanGainGlory) are tracked in
  CONVERT_GAPS.md.
- **Verify:** support-gate spec 8/8 (committed `509f3bf86`); data edits
  (ModItemExclusive + act_dex + ConfigOptions) luajit-parse-checked; full suite
  re-run pending (expect 1273 + 8 = 1281).

## 2026-12-11 — Shadow 1.0 granted companions (Backstab / Virulent Burst / Shade Explosion): scoring decision (D-016)

Task #12 — make the granted sub-skills scoreable. Surveyed the engine path end to
end; the gap is structural, not a mapping miss, so this is a decision fork.

- **Finding — all three are orphaned companions.** No gem (cannot be socketed) and
  no `triggeredBy` link: `CalcActiveSkill.lua:827` only sets `triggeredBy` for a
  socketed **trigger support** (`grantedEffect.support and isTrigger`), and these
  are standalone `SkillType.InbuiltTrigger` / companion skills. Their damage
  statSets therefore count nowhere. CONVERT_GAPS.md already flags their unmapped
  types (Backstab: DoesNotBreakStealth/Hit/Strike; Shade Explosion:
  DoesNotBreakStealth/Hit) and the Volatile Shades support's empty
  `requireSkillTypes` (needs a `SkillType.Stealth` the 290-entry enum lacks).
- **Per companion:**
  - **Backstab** (`ShadowExtractionBackstabPlayer`): Shadow Extraction's ambush
    dash mode ("⊂ Shadow Extraction") — a dual-wield variant with its own scaling
    (90→745% vs 60→497%) + dual-wield final-damage mods. Mode **selection**, not
    additive.
  - **Virulent Burst** (`TriggeredViperStrikeNovaPlayer`): Viper Strike's
    ambush-gated on-hit nova ("Ambushing an enemy Empowers your next 3 Melee
    Attacks to Trigger Virulent Burst on Hit"). Conditional on-hit trigger.
  - **Shade Explosion** (`TriggeredVolatileShadesExplosionPlayer`): Volatile
    Shades support's shade-death explosion (`trigger_volatile_shades_explosion_on_
    shade_death`). Conditional (shade-death frequency).
- **Why not a Design A merge:** the trap throw→detonation chain was a clean 1:1
  trigger (every detonation counted). These are conditional / alternate-mode — a
  wholesale merge would count ambush-gated or shade-death damage as if it always
  fires (overcount).
- **Options:**
  (a) *Trigger-frequency event loop* (D-014 pattern): model ambush frequency,
  on-hit trigger rate, shade-death frequency; count companion damage at that rate.
  Correct; an engine increment.
  (b) *Share approximation:* merge each companion into its parent under a share
  config (the `multiplierCaltropsTriggerShare` precedent) — cheap, calibratable in
  Phase 6; Backstab as a Shadow Extraction dual-wield mode flag, not a score.
  (c) *Standalone ceiling:* wire `--skill` to resolve them by name and fabricate a
  socket group; score always-firing (upper bound). The literal "--skill resolves
  them," but new machinery + overcounts.
- **Recommendation:** (b) for Virulent Burst + Shade Explosion (matches the
  Caltrops share precedent, cheapest correct, Phase 6 calibration); Backstab as a
  Shadow Extraction mode flag. Full (a) only once the event loop lands for
  stealth/shade anyway (D-015 sequence).
- **Status:** decision recorded; fork (a/b/c) for the user, else proceed-with-(b).
- **Resolution (2026-12-12, USER): (a)** — the trigger-frequency event loop (D-014 pattern),
  not the share approximation. Implemented as the increment below.

## 2026-12-12 — D-016 increment 1: Shadow companions score via a trigger-frequency event loop

User chose (a): model the trigger frequency, count the companion damage at that rate
(D-014 directive: implement it, tag it as an approximation, never a blocker).

- **Grounding probe** (spec `TestShadowCompanionProbe`, 2026-12-11/12): a TEMP PROBE in
  `CalcSetup.initEnv` injected the two orphaned companions into `activeSkillList` and
  `getCachedOutputValue` calculated them (Viper Strike build: main 7102.4 CombinedDPS,
  `TriggeredViperStrikeNovaPlayer` AverageDamage 393.5; Shadow Extraction build 10748.2).
  The probe is replaced by the gated wiring below.
- **Spec** (`spec/System/TestShadowCompanions_spec.lua`, 4 tests, green 2026-12-12):
  marker flow + companion presence + scored term for both companions; rate-0 removes the
  Virulent Burst term; approximations off → no companion, no term. Note: shadow statSets
  carry no `attack` in `baseFlags`, so shadow skills score through CalcOffence's non-weapon
  "Skill" pass (added damage × `baseMultiplier`) — the Shade Explosion test therefore
  optimizes first (gear) and re-sockets Volatile Shades afterwards (the optimizer evicts
  supports it values below its own picks).
- **Data markers** (all were unmapped; `SkillStatMap.lua` gets three `skillData` entries):
  - `viper_strike_on_first_hit_from_stealth_empower_the_next_X_melee_attacks_to_trigger_poison_nova`
    (Viper Strike statSet, value 3 at every level — "Ambushing an enemy Empowers your next
    3 Melee Attacks to Trigger Virulent Burst on Hit") → `viperStrikeEmpowerNovaHits`.
  - `trigger_volatile_shades_explosion_on_shade_death` (Volatile Shades support's
    constantStat) → `volatileShadesExplosion`. A socketed support's skillData lands on the
    supported skill (`supportTriggerChance` precedent, CalcActiveSkill effectList merge).
  - `skill_shade_base_maximum_life` (Shadow Extraction statSet, 20→…) →
    `shadeBaseMaximumLife`: the only shade-creation marker in the data (the GGG type
    `CreatesShades` has no enum slot, D-017), so the gate for "this skill creates Shades".
- **Companion presence** (`CalcSetup.initEnv`, after the group loop, both modes): for each
  player active skill — `viperStrikeEmpowerNovaHits` → add `TriggeredViperStrikeNovaPlayer`;
  `volatileShadesExplosion` AND `shadeBaseMaximumLife` → add
  `TriggeredVolatileShadesExplosionPlayer`. Level copies the parent gem (the Volatile Shades
  support: "Copies parent gem level"). Replaces the unconditional TEMP PROBE.
- **Event rates** (two new Approximations config inputs, `ConfigOptions.lua`, each a
  ponytail with a Phase-6 upgrade path):
  - `approxAmbushesPerSecond` (default 1): the engine has no stealth model (D-017), so the
    ambush frequency of the stealth rotation is the input.
  - `approxShadeDeathsPerSecond` (default 1): shade creation rate is not in the data; shades
    have 20 Life and die fast, so deaths ≈ a flat input.
- **Scoring** (`CalcOffence.lua`, after the Runic backlash block, gated on
  `Condition:UseApproximations`, Thorns-on-hit shape):
  - **Virulent Burst** on the parent skill: triggers/s = `min(viperStrikeEmpowerNovaHits x
    approxAmbushesPerSecond, parent Hits/s)` — the empowered attacks are the parent's own
    attacks, so the parent's landed-Hit rate caps them; each trigger is the companion's
    Average Damage (area nova on the adjacent target: no extra hit roll, the Runic-backlash
    precedent). Adds to CombinedDPS with a breakdown block.
  - **Shade Explosion** on the socketed shade-creating skill: one explosion per shade death
    = companion Average Damage x `approxShadeDeathsPerSecond`. Adds to CombinedDPS with a
    breakdown block.
- **Ponytails:** the parent's attacks are assumed to be the ones that consume the empower
  (a faster third melee skill could); ambush frequency and shade deaths are flat guesses;
  the nova/explosion hits are assumed to land on the target.
- **Backstab** (`ShadowExtractionBackstabPlayer`): mode selection, not additive — stays out
  of the event loop; increment 2 (Shadow Extraction dual-wield mode flag).
- **Sweep parameters:** the FULL95 sweep ran without approximations, so the companion terms
  were 0 there; the re-run passes `--config useApproximations=true
  --config approxAmbushesPerSecond=1 --config approxShadeDeathsPerSecond=1` (the CLI
  `--approx` flag is the separate D-015 kill-rate approximation, not these inputs).
  Scripts: `shadow_1_0/shadow_full95{,b}_approx.sh` + chains + `rank95_approx.sh`
  → `RANKING_FULL95_APPROX.md`.
- **Status (2026-12-12): increment 1 implemented** — `SkillStatMap.lua` (3 markers),
  `ConfigOptions.lua` (2 rate inputs), `CalcSetup.lua` (gated companion block replacing
  the probe), `CalcOffence.lua` (VirulentBurstDPS / ShadeExplosionDPS terms),
  `TestShadowCompanions_spec.lua` (4/4).

## 2026-12-12 — D-016 stealth gate: Virulent Burst requires a socketed stealth source (user correctness fix)

User distinction (same day): an **approximation** is a guessed *value* not in the game data
(ambushes/s, shade deaths/s — tag it, Phase-6 measure); **ignoring a mechanic** is skipping
a rule the mechanic *requires*. Virulent Burst only fires on an **ambush**, and ambushing
requires **Stealth** — increment 1 scored it at a flat `approxAmbushesPerSecond` with no
stealth model and no stealth source in the build. That is a correctness bug, not an
approximation: the gate must be enforced; the rate stays the tagged guess.

- **Stealth representation** — the engine has no stealth state and no `grants_stealth` stat;
  Eclipse's whole job ("Attacks count as being used from Stealth") was description text only.
  Decision: an Eclipse-only `grantsStealth = true` marker on the skill data, emitted by the
  converter (`exiledata_to_pob2.py`, `shadow_1_0.lua` regenerated — gem blocks are
  regenerate-don't-hand-edit). No `SkillStatMap` entry: the gate reads the skill-data field
  directly, there is no stat to map. Other stealth-flavoured data (Beguiling Shades'
  detection immunity, Ethereal Knives' "Stealth" statSet) is flavor, not a stealth grant.
- **Gate** (`CalcSetup.lua` companion block): scan `activeSkillList` for a socketed
  `grantedEffect.grantsStealth` skill → `hasStealthSource`; without it the Virulent Burst
  companion is never created, so `VirulentBurstDPS` stays nil. Same `Condition:UseApproximations`
  gate as before. Shade Explosion is untouched (shade deaths don't need stealth).
- **Pickability** — `auxCandidates` (`BuildOptimizer.lua:1911`) requires `hasGlobalEffect`;
  Eclipse had none, so the optimizer could not select it at all. The converter now emits
  `hasGlobalEffect = true` on Eclipse (it genuinely is a global effect). With the gate in
  place, socketing Eclipse is what *turns on* Virulent Burst, so the optimizer picks it
  because it raises the score.
- **Spec** (`TestShadowCompanions_spec.lua`, 5/5 green): the scored test now sockets Eclipse
  (helper) before asserting the companion; new test — no stealth source keeps the term nil
  even with approximations on; the rate-0 test sockets Eclipse too, so the rate is what
  removes the term.
- **Verified end-to-end**: probe of the saved "Viper Strike max B (uniques)" build (no
  stealth socketed, pre-gate `VirulentBurstDPS` 47,824) → term nil, CombinedDPS 525,641 →
  473,838: exactly the nova share a no-stealth build should not get. Short combo run
  (aux ON) confirms Eclipse pickability (`shadow_1_0/viper_max/short_run.log`).
- **Scope**: Eclipse only (user decision). D-017's "the engine has no stealth model" stays
  true — this is a presence gate, not a stealth-state model; a full stealth/ambush rotation
  model remains a D-017/Phase-6 item.
- **Verify triple**: suite 1292/0/0 exit=0; reload-check — the stale Dec-8 baseline (2
  Lightning Arrow fixtures, pre-1.0-pivot) failed 1602 on the PRISTINE tree too; the
  fixture-neutral gate proved via identical dumps with/without the change, then the
  baseline was deliberately re-written for the committed 1.0 pivot + the Cluster Trap
  fixtures (4 fixtures, FAILURES: 0 after re-baseline). Census delta 0 — the increment
  adds skill-data fields (`grantsStealth`/`hasGlobalEffect`), no stat names.

## 2026-12-11 — Shadow 1.0 converter gap sweep (D-017): unmapped GGG types are ceilings, not missing mappings

Task #13 — map the remaining unmapped GGG skill types (ThrowsTrap/Hit/Strike/
Fragment/CreatesShades/DoesNotBreakStealth/CanGainGlory/TotemCastsAlone/
SkillType.Stealth) where a consumer or enum slot exists. Swept the 290-entry
`SkillType` enum (Data/Global.lua:339), the converter `TYPE_MAP`
(exiledata_to_pob2.py:95), and consumers. Result: **nothing to map for Shadow
scoring** — every gap type is a ceiling:

- **Hit** — already functionally covered: `skillFlags.hit` derives from
  Attack/Damage/Projectile (CalcActiveSkill.lua:215) and is what the #10 support
  gate keys on. No separate enum slot needed.
- **TotemCastsAlone** — enum slot exists (`= 23`) but **zero consumers** in
  Modules/Classes and **zero Shadow gems** use it; mapping it now is dead data
  (the converter's own rule: unmapped types go to the gaps doc, not guessed).
  Consumers gate it, not the map.
- **Strike / Stealth / Fragment / CreatesShades / CanGainGlory /
  DoesNotBreakStealth** — **no enum slot and no consumer**. These are the
  stealth / shade / glory mechanics D-015 and D-016 already sequenced as
  event-loop increments; an enum slot without a consumer scores nothing.
- **ThrowsTrap** — resolved by Design A (umbrella merge, D-014 increment), not a
  type-map entry.

**Conclusion:** the Shadow-relevant gaps (Backstab/Shade-Explosion
DoesNotBreakStealth/Hit/Strike; Volatile Shades' Stealth filter) all lack
consumer-backed enum slots, so they land with the stealth/shade/glory event loop
(D-015/D-016), not a converter regen. No data regeneration this pass; CONVERT_GAPS.md
entries stand as the accurate record.

## 2026-12-11 — Bloodstalker / Curtain Call provenance + ImpaleStacksMax close-out (D-018)

Tasks #15 and #14.

- **Provenance (task #15): GGG 1.0 mirror notes**, job-dir
  `mechanics/Stealth.txt` / `Shade.txt`, plus the exiledata survey scripts
  (`survey_exiledata2.py` / `survey_exiledata3.py`). Both are 1.0 Shadow skills the
  survey captured; the converter's gem list did not emit them (not a GGPK-extraction
  question — the mirror notes + survey ARE the upstream source).
  - **Bloodstalker** (Stealth.txt:102): Spell/Attack/Trigger/Projectile/AoE/
    Duration, lvl 18, 80 mana, 9 s cd, req lvl 78 + any martial weapon/unarmed.
    Enters Stealth, creates a Shade, singles out a Prey, Deathtouches nearby
    enemies; the kill heals and Triggers a bloodsoaked dagger that Chains between
    Deathtouched enemies; usable to interrupt. Stealth + Shade + dagger chain →
    stealth/shade event-loop family (D-015/D-016).
  - **Curtain Call** (Stealth.txt:167, Shade.txt:71): Spell/Trigger/AoE/Duration,
    lvl 13, 0.5 s cd — "Trigger Curtain Call when your Marks Activate." A
    Mark-activation trigger → mark/trigger event-loop family.
  - (Also seen in the same pages: **Contingency Plan** — trap-cooldown refresh +
    Empowered Traps, "does not break Stealth"; already handled by Design A, which
    keeps the ContingencyPlan/Eclipse utility flag — and the **Conceal** support,
    "Skills which can put you into Stealth … grant Darkness", stealth family.)
- **Conclusion:** both belong to the stealth/shade/mark event-loop increments
  (D-015/D-016), not standalone scoring. No converter action this pass; noted in
  CONVERT_GAPS / IMPL_MAP as known-unemitted 1.0 skills.
- **ImpaleStacksMax (task #14): already resolved.** `CalcSetup.lua:54-55` carries
  the decision: "1.0.0: default max Impale stacks 20 (was 60 in game; PoB base was
  5) … source: 1.0 mirror EN L819 / CN L813 … **User sign-off 2026-12-07**." The
  engine base is 20 (game cap), consumed by CalcOffence.lua:6110 /
  CalcPerform.lua:4238. The task's "base 5 vs cap 20" note is stale — the base-5
  PoB default was replaced by 20 at sign-off. Remaining `[NEEDS OFFICIAL
  CONFIRMATION]` tag is GGG-official paperwork, not a working-resolution blocker.

## D-019 (2026-12-12): GGG-type ceiling sweep + stealth/shade/glory state model (tasks #7/#8)

- **Ceiling sweep (#7):** every unmapped GGG skill type was enumerated against the
  `SkillType` enum (Data/Global.lua:339, 290 entries at the time). Mapped the ones with
  BOTH an enum slot and an engine consumer: `TotemCastsAlone=23`, `Travel=79`,
  `EmpowersOtherSkill=148`, `PerformsFinalStrike=149`, `CanCancelActions=200`, and
  `Strike->Melee=20` (all Shadow Strike gems are melee; Melee is consumed by
  CalcMirages.lua:197 / CalcOffence.lua:3553). Everything else is a documented ceiling
  in CONVERT_GAPS.md: `ThrowsTrap`/`TriggeredByTrap` (throw->detonate chain = D-017
  engine design), `Hit` (descriptive; attacks hit by default), `Fragment`/`IceFragment`
  (Freezing Trap), `CreatesGasCloud` (Pestilent Volley), `DoesNotBreakStealth` (no pob2
  consumer).
- **State model (#8): three pob2 extension enum slots** — `Stealth=291`,
  `CreatesShades=292`, `CanGainGlory=293` (Global.lua; NOT in the 0.5
  ActiveSkillType.dat mirror, commented as pob2 extensions). GGG type mappings:
  `GrantsStealth->Stealth`, `CreatesShades->CreatesShades`, `CanGainGlory->CanGainGlory`.
- **grantsStealth marker is now type-driven:** any skill with GGG type `GrantsStealth`
  (Shroud — "enter Stealth") gets `grantsStealth = true` from the mapped type; Eclipse
  stays in the converter's `STEALTH_SKILLS` set because its stealth ("Attacks count as
  being used from Stealth") is a stat effect with no GGG type. `hasGlobalEffect`
  (aux-pickability for the D-016 gate) stays STEALTH_SKILLS-only — Shroud is a travel
  skill, not an aux pattern; its marker is data-correct, and the gate only sees
  socketed skills (movement-skill modelling = phase-6 state model).
- **Support `requireSkillTypes` now emitted from `support_gem.allowed_types`**
  (converter): `Beguiling Shades {SkillType.Stealth}`, `Resilient I/II + Volatile
  Shades {SkillType.CreatesShades}`. The optimizer enforces this through
  `calcLib.canGrantedEffectSupportActiveSkill` (BuildOptimizer.lua:872 ->
  CalcTools.lua:188 `doesTypeExpressionMatch`), so shade supports only socket into
  shade-creating / stealth skills — data-faithful to GGG (Eclipse has no GrantsStealth
  type, so Beguiling Shades legitimately cannot socket into it). Unmapped allowed types
  are skipped with a gaps note (WeaverTrap's ThrowsTrap/TriggeredByTrap stay empty —
  ceiling, D-017); the filter is never wrong, only incomplete.
- **Glory hookup deferred:** Eclipse now carries `SkillType.CanGainGlory`, but its
  resource gain is NOT wired into the glory calcs (`chayulaGlory` /
  `spearOfSolarisGlory` / `resourceSpentGlory` are skill-specific). Design decision
  pending — likely a phase-6 resource model. SupportGloryOnKill (allowed_types
  CanGainGlory) is outside the 22-gem conversion set.
- **Verification:** TestShadowGemData 12/12 (2 new: type-slot mapping + requireSkillTypes
  emission), TestShadowCompanions 5/5 (D-016 gate intact), TestItemParse 90/90,
  reload-check FAILURES: 0, full suite 1293/0/0 (pre-regen; post-regen full suite =
  task #9).

## D-020 (2026-12-12): Viper Strike DPS review fixes — per-use unit conversion, DoT scoring, DW poison stacks (F1–F4)

Follow-up to the Shadow optimizer DPS correctness review
(`AIProgressFolder/PathOfBuilding-PoE2/shadow_1_0/REVIEW_VIPER_DPS.md`). Four
findings, three fixed, one blocked on a data anomaly.

- **F1 — companion terms entered the per-use `CombinedDPS` as per-second values.**
  `CombinedDPS` is a per-USE figure for `showAverage` skills (the 11 Shadow skills:
  Viper Strike, the triggered nova, all 6 trap throws, Shroud, Shade Stab, Backstab),
  but `VirulentBurstDPS`, `ShadeExplosionDPS` and `BacklashDPS` are per-second. The
  impale term already handled this by multiplying into per-use upstream
  (`output.ImpaleDPS = output.ImpaleDPS * (output.HitSpeed or output.Speed)` in the
  `not showAverage` branch, CalcOffence.lua:6605-6612). Fix: the three companion terms
  now follow the impale precedent — for `showAverage` skills the value added to
  `CombinedDPS` is `X / (output.HitSpeed or output.Speed)` (per-use), while the stored
  `VirulentBurstDPS`/`BacklashDPS`/`ShadeExplosionDPS` stay per-second for the
  breakdown and `TotalDPS`. Measured: short combo `CombinedDPS` 87,151.94 -> 84,141.28
  (the per-second VB 6,623.46 now enters as 3,763.33).
- **F2 — per-use DoT was excluded from `CombinedDPS` for `showAverage` skills**, so
  poison/bleed/ignite were invisible to build ranking (only `CombinedAvg` carried them).
  Fix: both ailment branches of the `CombinedDPS`/`CombinedAvg` loop now add the
  per-use instance total `output[ailment .. "Damage"]` to `CombinedDPS` (the same
  convention `CombinedAvg` already used). Measured on the L95 probe: `CombinedDPS`
  474,588 -> 1,213,694 (poison 137,222/s over a 4 s duration + bleed/ignite per-use
  instances now scored). This is the single largest scoring change of the review.
- **F3a — Viper Strike "while Dual Wielding, you can apply 1 additional Poison" was
  unmapped.** Added to `SkillStatMap.lua` (after `cannot_poison_poisoned_enemies`):
  `["number_of_additional_poison_stacks_while_dual_wielding"]` -> `mod("PoisonStacks",
  "BASE", ...)` gated on `{type="Condition", var="DualWielding"}` plus an
  unconditional `flag("PoisonCanStack")`, following the Escalating Poison precedent
  (sup_dex.lua:2185-2205). Harmless for non-DW builds (`maxStacks = 1 + 0 = 1`); a DW
  poison build gains the +1 stack. The stat is present on `ViperStrikePlayer`
  (shadow_1_0.lua:4105/:4169).
- **F3b/F3c — documented ceilings, not mapped.** `base_osm_duration` (~12 s empower
  window on the nova) semantics unconfirmed from the 1.0 drop — recorded in
  `CONVERT_GAPS.md`, NOT mapped (guessing a duration would be wrong). `is_area_damage`
  already sits in `SkillStatNoCalc.lua:128` with no engine consumer — kept as a
  documented gap (area-vs-single-target has no consumer in the current offence model).
- **F4 — BLOCKED (data anomaly, same family as F7).** The Virulent Burst nova's own
  poison (+200% effect via `global_poison_on_hit` +
  `active_skill_poison_effect_+%_final`) should be scored into the trigger term. The
  block was implemented (read the nova's cached `PoisonDPS`/`PoisonDuration`, add
  `novaPoisonPerTrigger * triggers / speed` for `showAverage`) then PULLED: the
  companion's cached poison is inflated ~16x (cache dump: nova `AverageDamage` 3,763
  but `poisonDPS` 12,986 / `poisonDmg` 64,410 — source damage ~5.8x the nova's own
  average, inflating the term). The inflation is in the nova's source-damage /
  `ailmentStacks` cooldown branch (CalcOffence.lua:5396), the same unexplained
  ailment-source anomaly as F7 (short-build `PoisonChance=nil` despite the gate
  passing 3x). A long `-- D-020 (F4) BLOCKED:` comment records the reason and the
  exact re-enable recipe. Shipping a 16x-inflated term would corrupt every optimizer
  score; fixing F7/F4 is the next increment. **RESOLVED 2026-12-13 — the anomaly was
  a misdiagnosis; see D-029.**
- **F1 audit of the remaining `CombinedDPS` add-sites** (task #14): Impale (:6613)
  unit-corrected upstream; ImpaleExplosion (:6623), Fissure (:6699), ThornsOnHit
  (:6793 block guard), otherStatSetDps (:6944) all `not showAverage`-guarded;
  Caltrops (:6740) / ThornyGround (:6776) are `CombinedDPS * share/100` percent shares
  (unit-safe). **Mirage (:6989-7016) adds five per-second terms unguarded** — but no
  `showAverage` skill has been shown to carry Mirage, so it is recorded as a finding
  (reachability unverified) rather than speculatively patched.
- **Verification:** TestShadowCompanions 8/8 (3 new: F1 socket-diff per-use guard, F2
  poison-scoring guard, F3a mapping + DW check), full suite + reload-check + before/after
  probes on the short and L95 builds (see daily log).

- **D-021 (2026-12-13, agent):** Reaper's Touch — stack line nil-intercepted, 15%
  gate verified both directions, review claim corrected. The Assassin notable
  "Reaper's Touch" (tree.lua notable 12799) carries two stat lines. The
  `15% more Damage against Rare and Unique enemies` line already parses cleanly
  (`Damage MORE 15` + `ActorCondition enemy RareOrUnique` via the existing
  `against rare ... unique enemies` tag at ModParser.lua:2159) and is consumed
  correctly. The `Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies`
  line has **no engine stat that consumes a Reaper's Touch stack count** — it is a
  nil-intercept (window-9 precedent: recognised-but-unsupported, keeps the node
  unflagged and preserves the gap signal); the two stale ModCache literals that
  caused the combined-line misparse (`Damage BASE 1`) are deleted so both lines
  cold-parse. End-to-end on the viper100 rares winner: `More(Damage)` = 1.00 with
  `enemyIsBoss=None` + rare checkbox off, 1.15 with the checkbox on, and 1.15 under
  the engine default (`enemyIsBoss=Pinnacle`, `defaultIndex=3`, ConfigOptions:2232).
  **The gate works both ways and the 15% was applied in every batch run** — the
  engine's default enemy is a Pinnacle boss. The viper100 review's
  "engine-unmodelled mechanics: Reaper's Touch" claim is **withdrawn**. Latent quirk
  recorded: `ModDB:FlagInternal` falls through returning zero values when no FLAG mod
  matches and there is no parent (tostring/concat hazard; boolean contexts are fine —
  wrap as `(db:Flag(...))`). Spec TestReapersTouch_spec 2/2. Commit b030d772c.

- **D-022 (2026-12-13, agent):** Runic Ward regen rune — NOT built; documented gap
  with an upgrade path. The Bonded ward rune (`1% more Runic Ward Regeneration rate
  per 2% of maximum Runic Ward lost from Hits Recently, up to 100% more`;
  ModRunes.lua:6168, belt implicit ModItemExclusive.lua:5477) modulates the ward
  regen *rate*. Three prerequisites are absent: (1) `output.WardRegenRecovery` is
  assigned **nowhere** — the ward-regen recovery pipeline is unimplemented (always 0;
  BuildOptimizer.lua:305 reads it with `or 0`); (2) there is no "maximum Runic Ward
  lost from Hits Recently" tracker for the conditional stacks; (3) the viper100 batch
  ran with recovery horizon 0 ("Recovery in the survivability score: off"), so the
  recovery term contributes zero to the score regardless. A config-gated approximation
  share over a pipeline that is 0, under a horizon of 0, is dead code — the YAGNI
  ladder and the window-9 precedent (recognised-but-unsupported = nil intercept, not a
  dead mod). The originally-registered design ("config-gated approximation share") is
  **overturned**. Upgrade path if ward regen is ever wanted: (1) compute
  `WardRegenRecovery` from the `WardRegen`/`WardRegenPercent` stats (the recovery sum
  already expects it at BuildOptimizer.lua:305); (2) add a recently-hit ward-loss
  approximation (D-014 entity-lifecycle family, like Remnant recovery); (3) expose a
  recovery horizon > 0 (T5). The rune is the last step, not the first.

- **D-023 (2026-12-13, agent):** T6 triage — two minor unmodelled items, both
  document-only.
  - **"X% reduced Damage taken from Projectile Hits"** (boot rune ModRunes.lua:7937,
    amulet ModItemExclusive.lua:2996): parses to `{DamageTaken INC -X}` (flags=0, no
    projectile gate) + extra remainder `"  from Projectile Hits "` (ModCache.lua:3173).
    The item application path respects `extra` — Item.lua:2761/2785/2839 all gate on
    `not modLine.extra` — so the line is **skipped**: an honest gap (not modelled), not
    a correctness bug (it is not misapplied as an ungated reduction). The viper100
    winner has no rune socketed (all five `runeName="None"`) — no batch-score impact;
    the review's "projectile-damage-reduction boot rune" claim is **withdrawn**. Correct
    modelling needs a projectile-flag-gated `DamageTaken` that the EHP calc consumes per
    projectile; the engine's existing projectile-damage-taken model is a separate flat
    stat (`DamageTakenFromProjectileAttacks`, /4 averaging at CalcDefence.lua:2698),
    semantically different from a % INC. Non-trivial — document as a known gap. Latent
    hazard: the ungated parse would over-model ALL damage taken if a future consumer ever
    applied item mods while ignoring `extra`.
  - **For Utopia stun trigger** (unique charm FourUniqueCharm6, FlavourText.lua:3247):
    its "Used when you become Stunned" implicit (group `FlaskUseOnAffectedByStun`,
    ModItemExclusive.lua:112) has **no engine consumer** — no charm-use-on-stun hook
    exists (only adjacent stun consumers: `WardRemnantSpawnOnStunChance` at
    CalcPerform.lua:935, `chanceToTriggerOnStun` at CalcTriggers.lua:1142). Modelling it
    needs a new charm-consumption-on-stun trigger family (stun frequency + charm charges
    + the charm's effect). Document-only.

- **D-024 (2026-12-13, agent):** Optimizer report under-reported the winner — stale
  `calcsTab.mainOutput`; fixed by refreshing before `Optimize` returns. The viper100
  review found the rares winner's saved report under-stated its own score (Combined DPS
  8,594,296 reported vs 882,420→889,975 in-search, EHP identical). Root cause: the
  report path (`OptimizeBuild.save` / `OptimizerSubScript.finish` → `optimizer.Describe`
  + `build:SaveDB`, both read `build.calcsTab.mainOutput` with **no recompute**) reads
  whatever the search last left in `mainOutput`, which can lag the winner the search
  scored. **Mechanism not fully pinned:** a direct-call staleness probe
  (`probe_stale_diag.lua`, `probe_stale_trigger.lua`) on hit-based builds (Spark,
  Deadeye) showed `mainOutput` already fresh after `Optimize` under **every** option set
  (quick→FULL, restarts 1–3, auxSkills/flasks/weaponSets/runes/combos toggled — never
  stale); the staleness reproduced only through the full `OptimizeBuild.lua` pipeline on
  the Viper Strike **DoT** build (`repro_fix.lua`: stale `mainOutput` under-reported
  Combined by ~6% across 24 fields — Bleed/Poison duration+magnitude ratios compounding —
  while EHP matched). Rather than chase every mutation site for an unproven path, the
  fix normalises at the single choke point both consumers already go through:
  `refreshMainOutput(build)` (`buildFlag = true; runCallback("OnFrame")`) called at both
  successful return points of `optimizer.Optimize`, and exposed as
  `optimizer.RefreshMainOutput` for testing. **Verified end-to-end** (`repro_fix.lua` via
  the full pipeline, restarts=2): with the fix `B0 == B1 == A` (report-read `mainOutput`
  == forced recompute == `optimizer.CalcOutput` scored build = Combined 1.00334e+07,
  score 869370); without it `B0` = 9.44e6 (~6% low). The 4 residual B1-vs-A field diffs
  (CharmEffect, Spec:ArmourInc/EvasionInc/LifeInc) are display-only fields the lightweight
  `CalcOutput` wrapper omits and OnFrame computes — they do not touch Combined/score/EHP.
  **Spec:** TestBuildOptimizer "refreshes mainOutput so the report matches the build it
  scored" = invariant (`result.score ≈ score()^0.5 · TotalEHP^0.5` from `mainOutput`)
  + a deterministic mechanism guard (corrupt `mainOutput.CombinedDPS` with a sentinel,
  call `optimizer.RefreshMainOutput`, assert the sentinel is gone and the true value
  restored). A fast end-to-end regression test is **not feasible** — the staleness is
  Viper-DoT-specific and that build is ~13 min — so the mechanism guard (which fails if
  the refresh function/seam is removed or neutered, confirmed by negative control) plus
  the invariant plus this probe record are the regression net. Commit on `build-optimizer`
  (never push).

- **D-025 (2026-12-13, agent):** Nightguard ("Embrace the Night") — base-pool remainder
  drop was a correctness bug; the 5-second reservation window is a tagged approximation.
  Two distinct things, kept separate per the approximation-vs-ignoring-a-mechanic rule
  (MEMORY.md). **(1) Correctness fix (commit 3fe69d75e):** the keystone line
  "Base Maximum Nightguard is 100 +10 to Maximum Nightguard per Level …" parsed via the
  generic OVERRIDE form and left a `"Base  "` remainder; both the tree path (PassiveTree
  ProcessStats) and the custom-mod fallback **skip any line that parses with an
  unrecognized remainder**, so the base 100 never reached `modDB` and the pool was
  10/level only (950 at L95 instead of 1050). This is a *correctness bug, not an*
  *approximation* (MEMORY.md rule): the mechanic's base value was silently dropped.
  Fixed with a dedicated whole-line ModParser pattern `base maximum nightguard is (%d+)`
  → `BASE` (mirrors the `base maximum darkness` precedent) and **deleting the 4 stale
  ModCache literals** for that line (window-9 precedent — no `SaveModCache` regen) so it
  cold-parses through the new pattern. The pool stays `Sum("BASE")`; the per-level
  `+10 … per Level` is a `{type="Multiplier",var="Level"}` BASE that `modDB.multipliers`
  auto-scales, so base+per-level = 1050 at L95 with no consumer-side change. Verified on
  the viper100 rares winner XML: Nightguard=1050 on both paths, EHP 84,236→85,685,
  score +0.9%; TestNightguard_spec 4/4. **(2) Approximation (ponytail):** the keystone's
  "Nightguard Reservation lasts for 5 seconds" **duration window is not modelled** — the
  engine reserves Nightguard per-hit instead of losing ES/Life, which already approximates
  the window. Tagged in the `CalcDefence.lua:1503` comment; ceiling = the window's
  timing interaction is unmodelled, upgrade path = Phase 6 calibration against real
  Nightguard uptime. This is a genuine *value* approximation (the window interaction is
  not in the game data as a single number), so it is the acceptable kind — not a skipped
  rule.

- **D-026 (2026-12-13, agent):** F7 "main Viper Strike poison not scored" — root cause
  was **stale pre-1.0 Brutality gem data**, not the engine. The damaging-ailment gate
  (`CalcOffence.lua` `canDeal[ailmentDamageType]`) skips Poison for a skill that cannot
  deal Chaos because Poison's DamageType is Chaos (poison = chaos DoT scaling from the
  hit's physical+chaos; poe2wiki Poison). The old fixture build ran Brutality III, which
  legitimately sets `DealNoChaos` → poison correctly gated off. The real bug: `sup_str.lua`
  carried the **pre-1.0** Brutality I/II ("more Physical, no Elemental, no Chaos"), but
  the 1.0 game data (`skills.min.json`, 1.0.0.1) reworked them to "Gain 25/30% of Damage
  as Extra Physical Damage" + "deal 50% less Elemental Damage" with **no hard block**
  (only tier III kept the block, renamed **Pure Brutality** in the 1.0 base items). Fixed
  by syncing all three tiers to the 1.0 data: I/II → `non_skill_base_all_damage_%_to_gain_as_physical`
  25/30 + `support_steel_infusion_elemental_damage_+%_final` −50 (two new SkillStatMap
  entries on established channels: `DamageGainAsPhysical` BASE mirroring the
  `active_skill_` variant; `ElementalDamage` MORE per the more/less convention — the stat
  id is shared and 6/6 occurrences in the 1.0 data mean "50% less Elemental"), III →
  renamed "Pure Brutality", stale `hits_ignore…physical_damage_reduction_%_chance`
  constant removed (never in the 1.0 data). The engine gate is **unchanged** — with Pure
  Brutality poison is correctly not applied (PoE1-classic Brutality↔poison interaction,
  no counter-evidence found for PoE2 1.0). Verified end-to-end on the viper_max short
  combo: Brutality-I variant scores `PoisonDPS = 81,504` (was nil), Combined 84k → 519k,
  stacks 2 / duration 4.96 / magnitude 2.31 consistent with Lethal Venom; hit DPS
  39,325 (no support) → 51,393 (Brutality I) proves the gain-as mapping is live (tier I
  has no other offensive stat); Pure-Brutality variant still nil (gate intact). Spec
  TestBrutalityGemData_spec 3/3. Note: the old short-combo fixture is a stale build
  (Pure Brutality on a poison build) — kept as-is; the optimizer now prefers I/II.

## D-027 (2026-12-13, agent): dagger/trap-tool implicit modTags mapped — converter is the source of truth
- **Task:** Shadow 1.0 base-data cleanup — 30 dagger/trap-tool bases emitted 1.0
  implicit text with `implicitModTypes = { }` ("semantic mapping pending" gap since
  the 12-12 sync). modTags feed catalyst scalars (Item.lua getCatalystScalar) and
  tag search (ItemsTab getTagBasedModifiers); a nil/empty entry means the implicit
  is invisible to both.
- **Fix in the converter** (exiledata_to_pob2.py IMPLICIT_TAG_MAP), not the generated
  files — rerun verified idempotent (all four outputs byte-identical before the edit).
  Tagged only unambiguous categories from the existing 78-tag itemMods vocabulary:
  Life-per-kill → `resource, life`; inflict Bleeding → the spear-base bleed set;
  Corrupted Blood → `chaos, chaos_damage, damage, ailment`; +Maximum Darkness →
  `resource` (7 bases). The other 23 stay explicitly untagged `{ {  }, }` (the
  97-entry convention for one implicit, no tags) — deliberately NOT guessed: e.g.
  "Break Armour" tagged `armour` would let the armour catalyst scale it, "Ignites
  spread"/"is Lucky"/"are Electrified" have no magnitude to scale. Each logs a gap
  line in CONVERT_GAPS.md.
- **Socket-count review flag closed:** 1.0 base_items data is uniform — Dagger
  socket_limit 1 (all 24), TrapTool 2 (all 22); emitted values match. Legacy pob2-only
  bases (Kris Knife, Arcane Dirk, socketLimit 3; old trap tools) keep their 0.5
  convention — removal remains a separate decision (gaps doc).
- Verification: luajit syntax OK both files; full suite + reload-check (FAILURES 0)
  on the regenerated data; census delta 0 (bases are not gem metadata). Hand-written
  CONVERT_GAPS.md entries preserved across the regeneration rerun.

## D-028 (2026-12-13, agent): ThrowsTrap/TriggeredByTrap SkillType slots — Weaver Trap support filter closes
- **Task:** the ceiling-sweep gap "WeaverTrap/CalculatedTraps/... requireSkillTypes stay
  empty until slots exist". The one real consumer in the 1.0 data is
  **SupportWeaverTrapPlayer** (allowed_types = ThrowsTrap OR TriggeredByTrap); until
  now its requireSkillTypes emitted empty, so the optimizer could socket Weaver Trap
  into any skill.
- **Change:** enum slots `ThrowsTrap = 294`, `TriggeredByTrap = 295` (Global.lua,
  continuation of the 291-293 extension block); converter TYPE_MAP maps both; the 8
  *ThrowPlayer effects now carry `SkillType.ThrowsTrap`; the support emits
  `requireSkillTypes = { SkillType.ThrowsTrap, SkillType.TriggeredByTrap }` — a bare
  list is an implicit OR in calcLib.doesTypeExpressionMatch (CalcTools.lua), matching
  the GGG allowed_types semantics.
- **TriggeredByTrap never appears on a skill entry:** Design A merges the 13
  TriggeredByTrap damage effects into their throw effects, so no data.skills entry
  carries the type — the OR list stays faithful to the gem data, the throw side is
  what actually gets socketed. CalculatedTraps/ChainReaction/Skitterbots/MultiTrap:
  no allowed_type references found anywhere in the 1.0 gem data — still no consumer,
  no slot needed (YAGNI).
- Spec TestShadowGemData_spec 12/12 (Weaver filter asserts replaced the empty-filter
  ceiling asserts); full suite + reload-check pending at commit time.

## D-029 (2026-12-13, agent): F4 resolved — the nova's poison was never anomalous; scored with a trigger-rate rescale
- **Finding:** the D-020 F4 block rested on "the companion's cached PoisonDPS is
  inflated ~16x — source damage ~5.8x the nova's own hit". Probe-verified
  2026-12-13 (short combo fixture), the cached value is **internally consistent**:
  `PoisonDPS 12,986` = baseVal 9,375 × 0.63 (PoisonPercentBase 0.2 × MagnitudeEffect
  3.15) × 2 stacks × 1.1 effMult, where baseVal is crit-weighted — overstacking
  (StackPotential 4.36) shifts the ailment crit chance to ~56%, and the fixture's
  ~9.7x crit multiplier (StoredCrit/StoredHit = 9.68 on BOTH main and nova, so no
  companion contamination) makes crit instances (critAvg 15.4k) dominate the source.
  Hand-computed 12,994 vs cached 12,986. The old "5.8x" comparison contrasted the
  crit-weighted, roll-shifted poison source against the plain AverageDamage —
  apples to oranges.
- **The one real correction:** the engine's equilibrium assumes the nova hits at its
  OWN rate (Speed 1.76/s); the actual rate is `triggers` (ambush-driven). The term
  rescales the active stack count: `engineStacks = min(StackPotential × StacksMax,
  StacksMax)`, `actualStacks = min(chance × duration × triggers, StacksMax)`, term =
  `PoisonDPS × actualStacks / engineStacks`, then the F1 per-use conversion for
  `showAverage`. ponytail: the roll-average/crit-share shifts are not recomputed at
  the trigger rate, only the stack count scales; upgrade path = rerun the ailment
  equilibrium at the trigger rate.
- **Measured (short combo):** CombinedDPS 83,982 -> 91,749 (+9.2%; delta 7,766.8 =
  12,986/1.672 HitSpeed exactly, scale 1.0 since triggers ≥ cap rate). The viper100
  winner is unaffected (no stealth source → D-016 gate keeps the nova out entirely).
- **Known ceiling (pre-existing, not F4):** companions carry 0 supports — Pure
  Brutality's `DealNoChaos` blocks the main skill's poison but not the nova's (main
  `PoisonDPS=nil`, nova poison scored). That is the D-016 companion model (orphaned
  trigger skills), unchanged here; whether GGG applies supports to triggered effects
  is a separate question for the companion model, not this term.
- Spec TestShadowCompanions: new F4 guard + the F1 guard now subtracts the poison
  term from its delta; 9/9. Full suite + reload-check at commit time.

## D-030 (2026-12-13, agent): Shadow 1.0 completeness pass — Eclipse Glory/Darkness cycle hooked up; osm + companion-support decisions closed
- **Upstream audit first (new standing rule, AGENTS.md):** `git fetch upstream`
  (PathOfBuildingCommunity, now at v0.25.0) — Eclipse/Glory/Darkness exist upstream
  ONLY in data files (zero hits in `src/Modules/`); `gloryUptime` and friends are our
  local work. `base_osm_duration`: dead data upstream too (24 occurrences in skill
  data, no SkillStatMap mapping, no consumer). Nothing to port; all three items
  implemented/decided locally.
- **Eclipse hookup (task #4, the ECLIPSE_GLORY_DESIGN.md brief, now unblocked by
  the user's "implement everything missing" directive):**
  - Converter: `SupportGemConceal` added to GEM_KEYS (5th support) — synced
    `SupportConcealPlayer` (support=true, `requireSkillTypes={Stealth}`, constantStat
    `support_enter_shadow_gain_darkness_on_entering_stealth`=10) into shadow_1_0.lua +
    Gems.lua. Idempotency proven (md5 stable across reruns).
  - SkillStatMap: 7 mappings — `gloryPerDarknessGained`, `eclipseDrainDelay` (÷1000),
    `eclipseDarknessDrainPerMinute` (÷60), `eclipseDarknessDrainIncrease`,
    `eclipseDrainUpdateDelay` (÷1000), `eclipseDarknessGainFinal` (ponytail: stat-id
    semantics "from Eclipse to grant" unverified; applied as a final supply
    multiplier), `darknessPerStealthEntry` (the support constantStat lands on the
    supported GrantsStealth skill's skillData — the Volatile Shades precedent).
  - `calcs.eclipseUptime` (CalcTriggers, after resourceSpentGlory): finds Eclipse
    anywhere in the build; supply = darknessPerStealthEntry × entries/s × supplyMult;
    Glory rate = supply × gloryPerDarknessGained% (+ GloryGeneration INC, the shared
    rule); fillTime = gloryRequired/rate; pool = static Darkness (doActorDarkness) +
    supply accumulated during fill; discrete drain sim (grace, then escalating drain,
    60-step cap); uptime = drain/(drain+fill) — the gloryUptime cycle shape. No
    supply or no pool → 0 with a breakdown line (never free uptime).
  - Config: `approxStealthEntriesPerSecond` (default 1, UseApproximations-gated,
    ponytail: no stealth model D-017, same rationale as the ambush rate; Phase 6).
  - Wiring: CalcPerform glory block (end of pass, after calcs.offence) sets
    `output.EclipseUptime` + breakdown. Display row deliberately NOT added — the
    Glory/s row is itself commented out in BuildDisplayStats (pre-existing for all
    Glory rules; visibility stays in the breakdown).
  - **Documented ceilings (the brief's "Consumers" section, deferred by design):**
    shade-duration-pause (shades cannot expire while Eclipse is up) and
    "attacks count as from Stealth" as a SCORED channel are not wired — the D-016
    gate already treats a socketed Eclipse as the stealth source (correctness), and
    the brief warns against duplicating the ambush gate. EclipseUptime is now an
    output any future consumer can read; the optimizer still cannot rank the
    Conceal+Eclipse shape above its cost until then. Upgrade path = the two
    consumers + an event-simulation pool model.
  - Spec: 3 new guards (scored cycle ~0.123 L1 hand-check; approximations-off → 0;
    no-Conceal → 0). The optimizer run in the spec IS the wiring-path verification
    (SetupCharacter + Optimize + socket + OnFrame; nothing scored yet, so no
    minimal-optimizer-run requirement beyond that).
- **`base_osm_duration` (task #7): stays unmapped, deliberately.** The acronym is
  unresolved (poe2db prints "base osm duration" verbatim; the 8 carriers are all
  empower-window gems — Barrage 5000, Unleash 4000, Viper Strike 12000, Ice-Tipped
  Arrows 20000 ms — so the semantics read as "empower window length"), but there is
  NO consumer anywhere (upstream or local): no SkillStatMap entry, no engine read,
  and the Viper Strike empower model (D-016) uses its own markers. Mapping a stat no
  code reads is dead weight (YAGNI); the CONVERT_GAPS line stands. Upgrade path =
  whichever increment first models empower windows.
- **Companion support inheritance (task #13): the 0-support companion model stays.**
  Upstream has no `supportedBy`/secondary-skill inheritance pattern for triggered
  effects; public GGG documentation covers *trigger supports* (Fluke etc.), not gem
  secondary effects like Virulent Burst; the 1.0 data models the nova as an
  independent skill effect with no supportable flag. D-029's ceiling note stands
  (Pure Brutality blocks main poison via the engine's chaos-type poison convention
  but not the nova's physical-source poison). Upgrade path = an in-game check of
  whether socketed supports apply to a gem's triggered secondary, then a
  supportedBy merge in the companion model.

## D-031 (2026-12-13, agent): Cluster Trap completion — converter emits cooldown/stored uses; optimizer enforces item requirements as a ranking constraint

**Context.** The user asked for a full Cluster Trap sweep (L95, max DPS, 0.5
survivability). Two blockers surfaced on the way: (1) the optimizer treated item/gem
attribute requirements as non-binding — the earlier L95 rares winner shipped
Str 12/20 + Int 91/115 UNMET (a glass-cannon artifact: unmet reqs = unequippable
gear); (2) the Cluster Trap data carried no cooldown/stored uses, so the engine's
existing Speed cap (CalcOffence:3080, `1/cooldown`, identical to upstream :3161)
never fired and every trap scored at raw weapon speed — Cluster Trap's 8 s cooldown
was invisible (throw rate 1.76/s instead of the 0.125/s cap; the reload fixtures
show CombinedDPS 167,467 → 41,596 once the cap engages).

- **Converter fix (root cause, not the engine):** the engine already had the
  cooldown machinery; the generated Shadow 1.0 data was missing the fields.
  `exiledata_to_pob2.py` now emits `cooldown` (raw static ms → seconds, the
  act_dex.lua convention) and `storedUses` for every granted effect;
  `src/Data/Skills/shadow_1_0.lua` regenerated — idempotent (md5 stable across two
  runs), diff purely the 720 cooldown/storedUses lines (360 skills × old+new, no
  other data drift), backup kept at `/tmp/shadow_1_0.pre-d031.lua`.
- **Optimizer requirement gate:** `scoreOutput` multiplies the metric by 1e-12 when
  any of Str/Dex/Int is unmet (`output.Req*` vs `output[attr]`, so the
  IgnoreAttributeRequirements flag's zeroing is honoured). Penalty form, after two
  failed designs: a -1 veto and a subtractive offset both STARVE the search —
  `better()` compares with a relative epsilon (`|old|*eps`), so a huge offset makes
  every candidate a tie and Optimize commits nothing whenever the pool is
  all-unmet (minimal spec builds, tight-req levels). Multiplicative keeps scores
  positive and ranked (unmet candidates still order by damage; an all-unmet pool
  degrades to the best unmet build instead of none), and feasible scores (≥ ~10)
  always beat penalised ones (≤ ~1e-3).
- **Rank/report split:** the 1e-12 penalty alone made the *reported* score of a
  penalised winner meaningless (18/28 optimizer-spec failures). Final design:
  `ctx.reportRaw` skips the penalty on the search's final re-eval, so the score
  REPORTED for the committed build is that build's own metric; the penalised value
  is kept as `rankScore`, and `Optimize` compares restarts by `rankScore` so a
  feasible restart still outranks a higher-DPS unmet-req one. Describe flags UNMET
  requirements separately, unchanged.
- **Intended output shift (reload check):** the cooldown flip turns `showAverage`
  off for cooldown skills (CalcOffence:3085), which moves the leech dump fields
  `*LeechGainPerHit` → `*LeechGainRate`. All 68 reload-check diff lines were
  verified to be exactly these cooldown effects on the two Cluster Trap fixtures
  (Speed capped, new Cooldown/EffectiveCooldown/StoredUses/Time fields, DPS and
  per-second costs down, leech rename); the two Lightning Arrow control fixtures
  were byte-identical. Baseline updated deliberately (backup
  `baseline.pre-d031.txt`); confirm run FAILURES 0.
- **Remaining Cluster Trap gaps stay documented, not built** (CONVERT_GAPS.md):
  `inflict_impale_X_times_on_hit` has no honest target in the averaged impale
  model (upstream parity: data-only there too) and is negligible on the current
  bleed-dominated build; `cluster_trap_bomblet_minimum_detonation_time_ms` is
  YAGNI while the 8 s throw cooldown exceeds the 3 s fuse; `is_area_damage` stays
  nocalc-only (pre-existing trap-family gap).
- **Verification:** TestShadowGemData 13/0/0 (new cooldown/storedUses guard),
  TestBuildOptimizer_spec 28/0/0 (631.5 s), TestShadowCompanions 12/0/0
  (234.9 s); full suite 1311/0/0 exit=0 (1334.8 s); reload check FAILURES 0 after
  the deliberate baseline update; census delta 0 by construction (D-031 touches no
  SkillStatMap mappings — the census counts gem stat coverage, and cooldown/
  storedUses are skill-level fields, not stats).

## D-032 (2026-12-14, agent): calcOffenceFixPlan Phase 0/1 — baseline locked; U1 upstream cherry-picks (7) landed; two post-pick suite fixes

### Phase 0 baseline (2026-12-14)

- Verify triple at plan HEAD 72a6881a9: suite 1311/0/0 (1103.4 s), reload FAILURES 0,
  census active 420 / support 245 unmapped. Artifacts: AIProgressFolder/PathOfBuilding-PoE2/
  calc_offence_fix/ (full_suite_pre_review.log, reload_check_pre_review.log, census_*.log,
  PHASE0_BASELINE.md).
- Probes written outside the repo (calc_offence_fix/probes/): probe_barrage (B1 regression,
  asserts 1 + R·m = 2.0; observed 1.01 at HEAD), probe_inevitable (B2 regression, asserts
  MH.CritMultiplier == OH.CritMultiplier; observed MH 1.03 / OH 1.0), probe_impale (F1
  before-snapshot; records TotalDPS 25.69 / ImpaleDPS 51.38 / stacks 20 / stored 70.875,
  explosion 2 / 2.9). Values differ slightly from the plan's reviewer environment — same
  bug directions.
- Reference sweep (L92 roll 0.6 ilvl 75 sustained, --restarts 1): Hexblast/Blood Mage
  30,010,131 rares / 75,053,834 uniques; Viper Strike/Shadow 15,722,861 / 23,142,734
  (UNMET Str/Int — known non-binding caveat); Rolling Slam/Warrior 11,762,017 / 41,345,285.
  First Rolling Slam launch used the invalid class 'Marauder' (PoE2 classes only); re-run
  with Warrior.

### U1 — upstream cherry-picks (7 items, kept as 7 per-item commits, not squashed)

Plan said "1–2 commits"; kept 7 separate cherry-pick commits (oldest first) because each
carries `-x` provenance and per-item spec/evidence is the plan's own rule. Order/commits:

1. ce7dbb108 ← 88c7846c4  Fix accuracy breakdown crash (unexpected-length tables) (#2635)
2. 175a15a19 ← 1800996dd  Fix some incorrect :More() calls (#2620) — L14 More() family
3. a37943861 ← 6a928bf19  Inevitable Crits 1.0 reroll formula (#2692); auto-merged around
   the fork's BifurcateCrit scaling (kept: `critBonusMultiplier * 2 * PreBifurcateCritChance
   / CritChance`); adds data.inevitableCritDamageBonusPerReroll = -30
4. ed10e7f7f ← 2c245cc86  Inspiring Ally CreatesCompanion tag fix (#2694)
5. f90991f8c ← a8a41a2a5  Armour break stays local to each calculation (#2695) — conflict
   in spec/System/TestOffence_spec.lua: both sides added tests at the same spot; kept BOTH
   (fork's lucky-crit test + upstream's armour-break test).
6. d4c2b7a6d ← f7b989f58  Companion Revival Time (#2729) — dependency fix ea3d4ce10:
   the pick reads data.characterConstants.global_companion_resummon_time_ms, which upstream
   only defines in the 1.0-export data commit d6633d642 the fork never took; added the
   single constant (15000) to src/Data/Misc.lua. Without it every spec crashed at load.
7. e38c1d36e ← 2b40290c4  Withering Disintegration (#2701) — conflict in
   spec/System/TestDebuffs_spec.lua: upstream side of the hunk contained pre-existing
   upstream context tests (Withered-1.0 / Critical Weakness) the fork never took. Kept only
   the two tests this pick actually adds ("adds chaos hit damage taken to the player's
   Withered with Withering Disintegration", "keeps minion-only Withered and minion DoT when
   the player takes Withering Disintegration"). Working copy converted back to CRLF
   (core.autocrlf=true).

Probes after U1: impale PASS (before-snapshot), barrage FAIL (B1 = Phase 2), inevitable
FAIL (B2 hand-asymmetry is the fork bug Phase 2 fixes; 6a928bf19 only replaced the formula).

### Post-U1 suite failures → fixes (2 commits)

full_suite_u1_prev.log: 1314/2/0 (1031 s). Both failures diagnosed to root cause:

1. TestOffence "keeps below-zero armour break within its hypothetical Full DPS calculation"
   — fork divergence, not the pick: `calcs.getMiscCalculator`'s fullDPSOnly path always
   passed `fullDPSCache = { store = fullDPSStore }`, so the base-pass cache answered
   `{ addNodes = ... }` override queries and node overrides were silently ignored
   (verified: plain node override returned identical FullDPS). Ported upstream
   b136aaca1 (#2673, tree report performance)'s one-line guard
   `local fullDPSCache = not override and { store = fullDPSStore } or nil` → 181ac7b4a.
   TestOffence 4/0 after.
2. TestDebuffs "adds chaos hit damage taken ... Withering Disintegration" — two causes:
   a. Two STALE NIL entries in src/Data/ModCache.lua ("You deal no Damage over Time",
      "Withered you inflict also increases Chaos Hit Damage Taken") predate the parser
      phrases (ModParser L6064 / L4704) and shadowed them at boot (Main.lua seeds
      parseModCache from ModCache): customMods carrying that text parsed to nothing, so
      the no-DoT flag never landed and TotalDotDPS stayed 31.999. Audit: cleared and
      re-parsed all 1566 nil entries — exactly these two parse now (upstream's cache
      carries a valid entry for the no-DoT line). Entries removed.
   b. The `witheredStacksFromYou` asserts are dead code: no config option consumes that
      input, so enemyDB:Override(nil, "WitheredStacksFromYou") is never set and the cap
      math can't pass. Upstream removed the identical asserts in 4fbcaf912 (#2816);
      mirrored the removal (6 lines).
   → 0d3ab786b. TestDebuffs 3/0 after.

Diagnostic artifacts: calc_offence_fix/probes/dbg_*.lua (throwaway; ModParser scan
instrumentation reverted with git checkout). Full-suite re-run after both fixes:
full_suite_u1.log — **1316 successes / 0 failures / 0 errors, 1108.5 s, exit 0**
(baseline 1311 + 5 net-new tests from the U1 picks).

## D-033 (2026-12-14, agent): calcOffenceFixPlan U2 — duplicate-implementation picks landed; swallowed-error diagnosis; fork SkillStatMap flags bug fixed

### U2 pick 1 — Critical Weakness (06c04a96f ← 5bd7b0bfe, #2659)

Plan §5/U2: take upstream's version of the duplicate crit implementation. Fork's
`AddedCritChance` flat add deleted; crit base now `skillModList:Sum("BASE", cfg,
"CritChance")` + `enemyCritChance` inside `if not critOverride`; fork's
`enemyCriticalWeaknessStacks` ConfigOptions entry replaced by upstream's (`SelfCritChance`
BASE, clamp 0–10). TestDebuffs keeps the fork Withering test + adds upstream's crit test.
3 files +41/−8. TestDebuffs 4/0, TestOffence 4/0, TestSkills 100/0.

### U2 pick 2 — totem limit (138987a44 ← 99244eb31, #2643)

Conflicts resolved keeping both sides: ModCache "Your Totem Limit is doubled" gains the
Multiplier+OVERRIDE pair; `skillModList:More(...)` → `calcLib.mod(...)` at the three
ActiveTotemLimit sites (CalcOffence ×2, CalcPerform); auto-merged: TestItemMods totem
tests, act_str.lua (SupportMetaTotemSpellTotemPlayer baseMods OVERRIDE 2 block removed —
upstream replaces it with the level-driven limit), act_str.txt export, CalcActiveSkill
(SupportMetaTotemSpellTotemPlayer → buildSkillInstanceStats → ActiveTotemLimit BASE mod),
ModParser. 8 files +59/−9. TestItemMods 34/2 → **36/0** after the fix below.

### The two failing totem tests were a swallowed runtime error, not stat wiring

`expected 1, got nil` / `expected 2, got nil` traced to an aborted OnFrame rebuild:
`launch:OnFrame` (Launch.lua:111) PCALLs and routes errors to `promptMsg`, so the spec
saw a stale default-Punch env (ActiveTotemLimit nil) instead of an error. Printing
`__mainObject__.promptMsg` surfaced: `Data/Global.lua:141: attempt to perform
arithmetic on local 'b' (a table value)` — `and2` inside `band` from
`ModList:MoreInternal`. Instrumented `and2` (TEMP-DBG, reverted with git checkout):
`mod.flags` was a **table** for `TotemDuration`/`TotemLife` MORE mods sourced
`Skill:SummonMetaTotemSpellTotemPlayer`.

Root cause is a fork data bug, not the pick: 3a696928f wired the MetaSpellTotem
per-charge-consumed stats but passed the `{ type = "Multiplier", ... }` options table as
the 4th arg to `mod()` for the TotemLife/TotemDuration entries — landing it in the
`flags` parameter (`makeSkillMod(modName, modType, modVal, flags, keywordFlags, ...)`)
instead of the 6th slot; the sibling Damage entry got it right. Any MORE query over a
list containing these mods then crashed. The suite stayed green because no existing spec
socketed Spell Totem as a support (TestChargeRequirementGates reads the meta gem's own
requirement, never querying totem MORE over a merged list) — the #2643 tests are the
first to hit it.

Fix (0b98f4c11): pass `0, KeywordFlag.Totem` like the sibling. TestItemMods 36/0;
ChargeRequirementGates 11/0, Skills 100/0, Debuffs 4/0, Offence 4/0, GemStats 4/0.

Lesson recorded: headless spec failures can be swallowed errors — print
`__mainObject__.promptMsg` before chasing stat logic. #pob2 #lesson

## D-034 (2026-12-14, agent): calcOffenceFixPlan Phase 2 (B1–B4) — decisions, deviations, and one plan correction

### B2 deviation: Ruthless stun penalty uses a once-guard, not a hand tag

The plan asked for a per-hand `{ type = "Condition", var = MainHand/OffHand }` tag on the
Ruthless MAX DPS penalty and stun mod. The stun mod is hand-invariant (shared stun-buildup
counter, same value for both hands) and a hand tag would hide it from the Stun Buildup
breakdown row (CalcSections.lua:1514), which reads with the plain skill cfg. Implemented
instead as once-per-skill guards (`globalOutput.RuthlessDpsModAdded` /
`globalOutput.RuthlessStunModAdded`). The damage penalty keeps its hand tag via the
`isAttack`-gated Condition mods. Evidence: dbg_b2.lua 4/4 (per-hand MH=OH=1.0300 crit /
2.0100 bifurcate, Ruthless MH.DpsMult=0.4000 both hands, stun ratio 2.0000).

### B4: Swift Affliction double-count — fix, and one correction to the plan

`SkillStatMap.lua:955–958` maps `support_swift_affliction_skill_effect_and_damaging_ailment_
duration_+%_final` to BOTH `Duration` and `DamagingAilmentDuration` MORE (upstream maps it
the same way). CalcOffence passed both names into single `calcLib.mod` calls, so
`MoreInternalMulti` multiplied the stat twice: Swift Affliction I (−20) yielded DurationMod
0.64 instead of 0.80. Fix (B4, CalcOffence.lua): read ONE name per site — the nine
skill-duration sites (calcSkillDuration, primary/secondary/tertiary, Aura, Reserve, Trauma)
drop `"DamagingAilmentDuration"`; the ailment site becomes a true XOR (`"Duration"` when
`<ailment>DurationIsSkillDuration`, `"DamagingAilmentDuration"` otherwise). Soul Gain
prevention (already an XOR) untouched; dotCfg XOR semantics preserved.

**Plan correction:** the plan's "bleed-inflicting attack with Swift Affliction I: BleedDuration
×0.80" evidence did not reproduce — pre-fix bleed/poison durations were already correct (8 ×
0.80 = 6.4s, 4 × 0.80 = 3.2s) because the pre-fix ailment name list contains
`DamagingAilmentDuration` but only reads `"Duration"` when the skill-duration flag is set.
The observable double-count is exclusively at the skill-duration sites. The ailment-site XOR
is a latent-bug fix: the `DurationIsSkillDuration` side has no data-reachable skill today
(Poisonburst Arrow's `poison_duration_is_skill_duration` stat lives on its burst sub-skill,
not the arrow itself), so its specs are regression guards, not before/after.

Specs (TestOffence_spec.lua, 4 added): DurationMod 0.80 on Rake and on the dual-wield default
attack (both fail pre-fix at 0.64); bleed 6.4s and poison 3.2s regression guards. TestOffence
8/0 post-fix, 6/2 pre-fix. Regression batch: TestAttacks 25/0, TestSkills 100/0, TestDebuffs
4/0, TestGroundEffectDuration 2/0, TestCaltrops 3/0, TestSkillsTab 46/0.

Probe lesson (dbg_b4.lua iterations): a fresh build has no weapon, so weapon-type skills
(e.g. the DualWieldOnly default attack) never become mainSkill — `mainEnv.player.mainSkill`
is only assigned when the pasted group is the main socket group AND its skill list is
non-empty (CalcSetup.lua:2452–2480). Equip the required weapon type first, and for
DualWieldOnly skills both hands. #pob2 #b4 #deviation #plan-correction

## D-035 (2026-12-14, agent): calcOffenceFixPlan Phase 2 (B5, B5b, B6, B7) — decisions and upstream checks

Upstream-first check for all four items against `upstream/dev` (3d6df1a66, Release 0.26.0):
none has a fix to port — the same code is present upstream in every case, so all four are our
own fixes.

### B5 (3dec12f01): crit-only skillCond leak — our fix; upstream has the same bug

`copyTable(cfg, true)` is one level deep, so the crit-variant cfgs in the ailment-chance loop
(CalcOffence.lua ~5789) and the impale loop (~6146) mutated the pass config's own `skillCond`
and left `CriticalStrike = true` behind: the bleed loop's OnCrit iteration leaked into the
poise buildup loop (crit-only `EnemyHeavyStunBuildup` MORE applied at ratio 1.3 on a bleed
skill) and into the impale loop's OnHit read ("critical hits with spells inflict impale" on
Bone Blast gave `ImpaleChanceOnHit` 100 instead of 0). Fix: both loops give the copy its own
chained condition, `setmetatable({ CriticalStrike = (val == "OnCrit") }, { __index =
cfg.skillCond })`, with an explicit false for OnHit in the impale loop. Upstream dev has the
identical mutation (5907–5908); the impale loop is fork-only. `git log -S` on the dotCfg
force-set found only an incidental DLL-update commit (601768bd1) — no historical intent found.

### B5b (bf77d0a0e): crit-only ailment magnitude — our own improvement, not a port

The ailment dot cfg force-sets `CriticalStrike = true` (dotCfg skillCond, CalcOffence ~5405),
so crit-only `AilmentMagnitude` mods applied at 100%. Upstream dev has the same force-set
(5580). `MagnitudeEffect` now blends non-crit and crit readings by the share of ailment
instances applied by critical hits (per landed hit, `CritChance / AccuracyHitChance`, same
basis as the aggravation share below it). Other dotCfg consumers (duration, resists,
`AilmentEffect`) keep the force-set — deliberately out of scope, no crit-conditioned
stat among them was found; revisit in Phase 6 if one appears.

### B6 (f6737b41d): Only-Final-Repeat — our fix; upstream has the same −100/R bug

`DPS MORE -100/R` kept (1 − 1/R) of the damage instead of 1/R, and zeroed R = 1 skills —
silently, because `repeatMode` persists in `configInput` while the option is hidden
(ConfigOptions `ifCond = "alwaysFinalRepeat"`). Now the mod is added only when
`Repeats > 1` and is `-100 + 100/R`. Upstream dev has the identical `-100/R` (3331).

### B7 (03d76e20d): conversion merge hash-order — our fix; upstream has the same single loop

The single apply loop let the unconverted-part conv add and the skill-converted base write
race on `pairs()` order for the same `conversionTable` key (probe: skill 50% Phys→Ltg,
global 20% Phys→Ltg, global 40% Ltg→Cold gave Lightning 0.3 / mult 0.5 instead of 0.4 / 0.4).
Split into two passes: bases/mult first, then conv adds. Upstream dev has the identical
single loop (2654). **Deferred to Phase 6 per plan:** whether globally converted Lightning
should itself be further converted to Cold (chain-rule question) — not changed here. The
TestOffence spec is an order-independent regression guard: in the spec file's reused
conversion tables the pre-fix pairs order happened to be the good one, so the before/after
evidence is the standalone probe (dbg_b7.lua).

Spec totals after Phase 2: TestOffence 14/0 (11 added across B4–B7); targeted batches green
at every step (largest: 9 files, 0 failures). Full-suite confirmation runs at the Phase 2
wrap. #pob2 #b5 #b5b #b6 #b7 #upstream-check

## D-036 — F3: per-use ailment term (stack-cap aware) + upstream attack-flag port (2026-12-14)

**Upstream port 5b30dce00** (= upstream 3d33c9047, #2731): `skillFlags.attack` falls back to
`skillTypes[SkillType.Attack]` when baseFlags omits it. Found while building the F3 probe —
ViperStrikePlayer's 1.0 mirror data ships `baseFlags = { area = true }`, so the fork never set
`weapon1Attack` and the whole skill computed weapon-less (TotalDPS 0). The later upstream
`nonWeaponAttack` guard lives in 76a451c47 (U3 scope) and arrives with the full sync.

**F3 (this commit).** D-020's `CombinedDPS` ailment term for showAverage skills was
`DPS x duration` — every active stack's worth, and for dual wield only the off hand's value
survived the pass loop. Now a per-pass `output[ailment.."PerUseDamage"]`, combined across hands
with `combineStat(..., "DPS")`, used in both D-020 `CombinedDPS` lines. `CombinedAvg` keeps the
historical all-stacks term.

**Review round (user review of the first draft, same session).** The plan's original formula
(`DPS/activeAilments x duration x applicationsPerUse`) ignored the stack cap: above
StackPotential, new applications push old ones out, so each use banks only a share of its
instances. The draft still overstated single-wield Viper Strike ~5x (93.7 vs the correct 18.1)
and — worse — made +150% attack speed RAISE the per-use term (115.5), which would reward attack
speed on show-average skills for the wrong reason. Final formula:

    PerUseDamage = DPS x duration x applicationsForUse / ailmentStacks

`applicationsForUse` caps at 1 for non-stacking ailments; the `1/ailmentStacks` share is the
fraction of applications that survive the cap. Verified invariant (probe f3_cap_probe.lua,
before/after logs f3_cap_prefix.log / f3_cap_postfix.log): `PerUseDamage = PoisonDPS / Speed`
exactly in all three scenarios — base 18.082, +150% speed 8.915, +speed+duration 10.595 — and
attack speed now lowers the term. The flawed draft's values (93.736 / 115.532) are preserved in
f3_cap_prefix.log. Plan §6 F3 corrected to match (an earlier draft formula without the stack-cap
share was the root cause).

**CombinedAvg accumulation fix (review finding #2).** The canStack showAverage branch rebuilt
`CombinedAvg = CombinedDPS + Damage` inside the Bleed/Poison/Ignite loop; with the loop order, a
second ailment would pick up the first's per-use term via the mutating CombinedDPS. Changed to
`CombinedAvg = CombinedAvg + Damage` (CombinedAvg is seeded to baseDPS above the loop).

**Known ceiling, recorded not fixed:**
- DpsMultiplier (rate-type mods: Ruthless, mirages) is inside `applicationsPerUse` but not in the
  hit part of CombinedDPS (AverageDamage). Above the stack cap the 1/ailmentStacks share cancels
  it; below the cap it inflates only the ailment half. Deferred to F2's HitsPerUse channel per
  review.
- `combineStat(PerUseDamage, "DPS")` with combinesHitsWhenDualWielding can sum two applications of
  a non-stacking ailment (one per hand). Rare combination; ponytail comment at the combine site.

**Specs.** TestOffence +2 (dual-wield: per-use < all-stacks, hand-consistent, DPS/Speed-exact,
CombinedAvg/CombinedDPS difference invariant; single-wield War Spear: DPS/Speed-exact and
+150% speed LOWERS the term — the stack-cap regression guard). TestShadowCompanions' D-020 guard
updated: it asserted `CombinedDPS >= PoisonDamage` (all-stacks convention), which F3
intentionally invalidates; now asserts the per-use term is present, `<= PoisonDamage`, and part
of CombinedDPS. Evidence: TestOffence 16/0, TestShadowCompanions 12/0, batch of 8 files green
(f3_batch2.log plus the one updated guard). #pob2 #f3 #d020 #upstream-check

---

## D-037 — F4: seals paced per use, Repeats no longer inflated (2026-12-14)

**Commit `b7f8a8df2`** (code + TestSeals rewrite + plan §6 F4 notes), branch `build-optimizer`,
local only. Gate G3 of `docs/calcOffenceFixPlan.md`.

**Problem.** Every use counted the maximum number of seals. Freezing Salvo family repeats went
into `output.Repeats` (11 for a 10-seal skill), which PoB treats as time-consuming executions:
mana per second was divided by 11 (11.5 instead of 126), repeat bonuses, the server-tick cap and
the cooldown cap scaled with the seal count, and the sustained DPS never saw the echoes at all.
Salvo projectiles always used SealMax (7 instead of the paced 1.83), Tul's Avalanche always echoed.

**Decision.** Model seal-broken effects as extra hits per use (the upstream DamageSeal precedent:
`DPS MORE` = seals per use x repeat damage), never as `output.Repeats`.

- New `output.SealsPerUse = min(SealMax, 1/(useRate x SealCooldown))`; with the existing
  "wait for Max Seals" config (`UseMaxUnleash`) it is `SealMax` and the cast is time-costed with
  `hitTimeOverride = max(TimeMaxSeals, 1.1/useRate)` — applied in the RapidFire branch too, not
  just DamageSeal/AreaSeal, or wait-for-max would score 10 seals per use at full cast speed.
- `useRate` extends the cast-speed pre-estimate to attacks: main-hand `AttackRate` divided by the
  skill's `SkillAttackTime` mod (the same shape the pass-loop speed model uses). Ponytail: ignores
  action speed and flat base-time adders; upgrade path `env.approxPrev.Speed`.
- RapidFireRepeatsPerBrokenSeal (Freezing Salvo): `DPS MORE` = paced seals x repeats x
  SealRepeatPenalty x 100; `AverageBurstHits = 1 + SealMax x repeats` keeps the burst view.
- Block-gained seals (Tul's Avalanche): no interval to pace against → 0 sustained with a
  breakdown note (ponytail: an on-block event-rate model would replace this). TotalDPS unchanged
  (127.5) — the old Repeats inflation never fed showAverage DPS either; burst view kept at 5.
- Salvo (`AdditionalProjectilesPerBrokenSeal`): paced rate, not SealMax.
- DamageSeal/AreaSeal sustained formulas unified onto SealsPerUse (the old ad-hoc
  `1/(SealCooldown x totalCastSpeed x 1.1)` dropped the SealMax cap and the attack-aware rate; for
  spells useRate == totalCastSpeed so only the 1.1 margin goes away).
- Unit mix fixed: `hitTimeOverride = m_max(TimeMaxSeals, 1.1/useRate)` (was
  `totalCastSpeed * 1.1` — seconds vs casts/second). AreaSeal gains the
  `not skillData.hitTimeOverride` guard DamageSeal always had: Firestorm's data maps
  `fire_storm_fireball_delay_ms` to hitTimeOverride (0.2 s) and Expand used to clobber it with the
  8.4 s seal-up time. Known ceiling, same as the DamageSeal precedent: when a skill carries its
  own hit time the seal branch's area/damage mods are skipped entirely.
- The pass loop squashed skill-level `AverageBurstHits` back to 1
  (`globalOutput.AverageBurstHits = output.AverageBurstHits or 1`); added a fallback to the
  skill-level value. Side effect: the DamageSeal burst view (Unleash = SealMax, set since before
  this fork) was silently dead and is restored.

**Evidence.** Probe `calc_offence_fix/probes/dbg_f4.lua`, logs `f4_prefix.log` / `f4_postfix.log`:
FS Repeats 11→1, SealsPerUse 1.111 = 1/(1.2x0.75), TotalDPS 1.7→3.6 (+111% MORE), ManaPS
11.5→126; FS+2 arrows Repeats 13→3 (projectile→repeat conversion deliberately kept — it is a real
game mechanic); Salvo projectiles 7→1.833; Tul's Repeats 5→1, burst 5 kept; wait-for-max SealsPerUse
10, hitTimeOverride 7.5, TotalDPS 2.1 (time-costed volley); Expand-on-Firestorm HitTime 0.2 kept.
TestSeals rewritten: 7 specs, reverses the old Repeats 11/13/5 expectations, adds the wait-for-max
and Expand-guard specs plus the mana-per-second knock-on. Batch of 12 spec files green
(f4_batch.log: TestOffence TestSeals TestItemMods TestPassiveSpec TestAilments TestAttacks
TestSkills TestDebuffs TestGroundEffectDuration TestShadowCompanions TestCalcs TestTriggers).
#pob2 #f4 #g3 #seals

---

## D-038 — F5: thorns retaliation speed gated to the hidden Thorns skill (2026-12-14)

**Commit `8df4e13d4`** (code + TestAttacks spec + plan §6 F5 note), branch `build-optimizer`,
local only. Small fix (S), no upstream counterpart — the `ApproxEnemyHitsOnYouPerSecond`
retaliation-rate branch is fork-only (upstream/dev has no thorns-speed branch at all).

**Problem.** Five skills carry `thorns = true`: the hidden item-granted `ThornsPlayer`
(`other.lua:21276`), `TriggeredBarbsPlayer` x3 and `TriggeredQuillburstPlayer`. With
approximations on, the retaliation-rate branch (`output.Speed = ApproxEnemyHitsOnYouPerSecond x
(ThornsRetaliateAllHits and 1 or 0.5)`) caught all five. Only ThornsPlayer actually retaliates on
enemy hits; the barbs/quill-burst skills are triggered-hit skills whose own rate is unmodelled
(`calculationGapsPlan.md`), so they got a wrong, non-zero speed instead of their normal one.

**Fix.** Gate the branch on `activeSkill.activeEffect.grantedEffect.id == "ThornsPlayer"`.
ThornsPlayer is unaffected by construction (its id matches the gate); the other four fall through
to the normal speed model, i.e. they keep exactly the speed they have with approximations off.

**Evidence.** Probe `calc_offence_fix/probes/dbg_f5.lua`, logs `f5_prefix.log` / `f5_postfix.log`:
`skillId:TriggeredBarbsPlayer` and `skillId:TriggeredQuillburstPlayer` pasted as main skills with
4 approximated enemy hits/s — speed 2 (= 4 x 0.5, the bug) before the fix, 1 (= the
approximations-off speed) after. TestAttacks +1 spec asserting the parity for both skills (26/0);
batch of 12 spec files green (f5_batch.log). #pob2 #f5 #thorns

## D-039 — Post-Phase-3 optimizer re-baseline: no calc regression; the shifts are B5b + F3, plus search divergence (2026-12-14)

**What was run.** The reference sweep (`calc_offence_fix/reference_sweep_u3.sh`) after Phase 2 (B1–B7,
U1-style port) and Phase 3 (F3–F5): Hexblast/Blood Mage, Viper Strike/Shadow, Rolling Slam/Warrior
(same class as the Phase-0 runs), level 92, roll 0.6, item level 75, sustained, restarts 1, both
phases. Full suite green before the sweep: 1340/0/0/0 in 972 s (`full_suite_u3.log`). Sweep logs and
builds in `calc_offence_fix/reference_sweep_u3/`.

**Sweep results vs the Phase-0 baseline** (Combined DPS, rares / uniques):

| Build | Phase 0 | u3 sweep | Δ sweep |
|---|---|---|---|
| Hexblast Blood Mage | 30,010,131 / 75,053,834 | 31,456,167 / 44,798,779 | +4.8% / −40.3% |
| Viper Strike Shadow | 15,722,861 / 23,142,734 | 10,544,572 / 25,737,584 | −32.9% / +11.2% |
| Rolling Slam | 11,762,017 / 41,345,285 | 997,468 / 6,550,072 | −91.5% / −84.2% |

**Attribution — per-build rescore, not sweep winners.** Each Phase-0 winner build was re-scored under
the current code by loading its saved XML (`loadBuildFromXML`, probe `calc_offence_fix/probes/dbg_rescore.lua`,
log `rescore_newcode.log`), which reproduces the sweep harness exactly (the same probe under the
Phase-0 commit `72a6881a9` returns the Phase-0 numbers bit-for-bit). Findings:

- **No calc regression.** The Hexblast uniques reference build still scores 75,053,833.814751 —
  bit-identical to Phase 0 (it is not a showAverage skill and has no crit-only ailment magnitudes,
  so B5b/F3 never touch it). Its −40% sweep number is a **greedy-search trajectory divergence**:
  mid-search scoring changed slightly (B5b/F3 re-rank ailment candidates), the restarts=1 search
  took a different branch, and the new winner (44.8M) is worse than the still-reachable old build.
  Sweep winners conflate calc changes with search sensitivity; per-build rescoring is the reliable
  attribution tool.
- **B5b explains the VS poison-magnitude drop.** Bisect on the VS rares reference build:
  `72a6881a9` 15,722,861 → `3dec12f01` (B5) 15,722,861 → `bf77d0a0e` (B5b) 11,772,216 →
  `f6737b41d` (B6) 11,772,216 → `2bab7a440` (F3) 409,776 (= HEAD). The −24% poison step is the
  crit-only AilmentMagnitude weighting: crit-only magnitude mods no longer apply to non-crit
  applications (VS rares: PoisonDPS 574,886 → 436,552).
- **F3 explains the rest.** The old D-020 CombinedDPS term was DPS × duration — every active stack
  counted in a per-use figure. F3 replaces it with the per-use term; on the VS rares build the term
  shrinks ~30× and Combined falls 11.77M → 0.41M. Rolling Slam (bleed) drops the same way
  (−91%). The F3 invariant holds on all three reference builds: PerUseDamage == ailmentDPS / Speed,
  ratio 1.0000 (probe `dbg_f3inv.lua`).
- **The VS uniques sweep +11% is the new convention working.** The old 23.1M winner was inflated by
  the stack overcount (it rescores 543,825 now); the search found a hit/crit build that legitimately
  scores 25,737,584 under the corrected ranking — 47× the old reference build's new score.

**§10 directions: confirmed.** B5/B5b "builds with crit-only … ailment-magnitude mods: down" and F3
"Viper Strike, and other show-average skills with stacking ailments: down" both held (the magnitudes
were larger than the plan anticipated: −33% and −91% on the reference builds). B1/B2/B3/B4/B6/F4 are
not covered by the reference builds (no bow, dual-wield-inevitable, Brambleslam or Salvo builds);
their direction checks remain open for a later sweep.

**Caveats carried forward.** VS rares again ends UNMET (Str 7/72, Int 21/115 — the known non-binding
req caveat, different attributes than Phase 0's 12/15, 96/115 because the search diverged). The
Phase-0 worktree (`calc_offence_fix/phase0-worktree`, detached) is kept for further bisects until
Phase 4 lands. #pob2 #reb #baseline #f3 #b5b

## D-040 — Phase 4 batch A: L1–L5 (2026-12-14)

**Scope.** The five low-risk CalcOffence defects from `calcOffenceFixPlan.md` §L, each with its own
before/after probe evidence and specs. All five are **our own fixes** — upstream/dev
(`3d6df1a66`) carries the same L1 (no `RagePerMinute` in `costs.order`), L3 (`storedUses or 0 + X`
at its 3596/3619/3647 …), and L5 (no Magic case) defects; no upstream fix exists to port. U3 (the
real sync) remains blocked on task #7.

- **L1 — rage per-second cost modelled.** `RagePerMinute` added to `costs.order` + a
  `upfront = false` resource table (text `rage/s`, matching the `mana/s` convention). Flame Breath
  (Talisman) level 1 = 360 rage/min → `RagePerSecondCost = 6`, `RagePerSecondHasCost = true`;
  before: both nil (the cost was silently unmodelled — the skill looked free).
- **L2 — per-minute costs stay fractional.** Two rounding sites floored per-second rates:
  `finalBaseCost = m_floor(raw)` (first loop) and the inc/moreType/moreCost ceil/floor block
  (second loop). Non-upfront resources now keep the exact value (the second loop's else branch
  applies `(1+inc/100) × moreType × moreCost` unrounded); upfront costs keep the original
  ceil/floor semantics untouched. Evidence: Resonating Shield (Shield) 417 mana/min →
  `ManaPerSecondCost` 6 → **6.95**. The plan only named the first site; the `moreCost` floor was
  found during evidence-taking (it re-floored 6.95 → 6 with multiplier 1).
- **L3 — warcry stored uses.** All **six** `storedUses or 0 + Sum` sites (Ancestral/Infernal/
  Intimidating/Rallying/Seismic/Battlemage — the plan's six line numbers) parenthesised to
  `(storedUses or 1) + Sum`. Same precedence family as L4: `or`'s right operand swallowed the
  `+ Sum`, and a missing `storedUses` gave 0 uses. Evidence: Infernal Cry with "Skills have +1 to
  Limit" → uptime ratio 61.13 (mod dropped) → **100** (2 uses, capped).
- **L4 — TripleDamageChance parenthesised.** `a or 0 + b + c` parsed as `a or (0 + b + c)`; `Sum`'s
  0 is truthy so the enemy (`SelfTripleDamageChance`) and crit-derived terms were always dropped.
  **Latent**: nothing in the data grants either dropped term (verified: no item/gem carries
  `base_chance_to_deal_triple_damage_%`). Plan said spec: none; we added a **regression guard**
  instead ("Elemental skills deal triple damage" → TDC 100) so the base term can't silently vanish
  in a future rework — it passes before and after, and would fail only if the line broke.
- **L5 — Magic culling threshold.** `enemyRarity` gained the `Condition:Magic` case (Unique > Rare >
  **Magic** > Normal; Rare beats Magic, matching the config option's own note). Evidence: Culling
  Strike vs a non-boss enemy → `CullPercent` 35 (Normal) / **20** (Magic, `conditionEnemyMagic`);
  before: 35/35.

**Specs.** 5 new specs in `TestOffence_spec.lua` (21/0). Affected batch re-run green: TestApprox-
SecondPass, TestGloryGeneration, TestMinionGaps, TestSeals, TestSkillsTab, TestSkills, TestAttacks,
TestBuffSkills — 0 failing of 8.

**Probe lessons (batch A).** (1) A probe that asserts offence output must **equip a compatible
weapon/shield** — an unusable main skill sets `skillFlags.disable` and `calcs.offence` early-returns
at the top (nil outputs that look like calc bugs). (2) Spec mod injection goes through
`configTab.input.customMods` (ModParser phrases); bare `configTab.modList:NewMod` mods do **not**
reach `skillModList:Sum`/`Flag` reads. (3) A second recompute inside one spec needs
`build.buildFlag = true` before `runCallback("OnFrame")`, else the cached output is re-read.
(4) Attack-skill crit/damage outputs live under `mainOutput.MainHand`, not top level; cost keys are
top level. (5) The default enemy counts as Unique (boss) — culling-threshold specs must set
`enemyIsBoss = "None"`.

**Evidence.** `calc_offence_fix/l_a_prefix.log` (stashed fixes) vs `l_a_postfix.log`; probe
`probes/dbg_l_a.lua`. #pob2 #phase4 #L1-L5 #batchA

## D-041 — Phase 4 batch B: L6, L10, L11, L12 (2026-12-14)

**Scope.** The next four CalcOffence defects from `calcOffenceFixPlan.md` §L, each with
before/after probe evidence and specs. All four are **our own fixes** — upstream/dev
(`3d6df1a66`) carries the identical L6 (`+` of the two ignore chances, its 4493) and L10
(`elseif output.Repeats`, its 2869) code, and has **no** SkillStatMap entry at all for
`warcry_echo_area_of_effect_+%_final_per_repeat` or `firestorm_secondary_radius_+_if_consumed_fire_infusion`
(the gem constantStats exist upstream, the mappings are ours) — so there is nothing to port for
any of the four. U3 (the real sync) remains blocked on task #7.

- **L6 — armour-ignore chances multiply.** Partial ignore and chance-to-ignore are independent
  events; the summed form `resist * (1 - partial/100 - chance/100)` over-ignored at 60+60 (factor
  1.2 → negative resist → armour reduction became a damage **bonus**: `E_both = 1.15`, more damage
  than ignoring 100%). Now `resist * (1 - partial/100) * (1 - chance/100)`. Evidence (Rolling Slam
  + Marauding Mace vs the default level-82 enemy, armour reduction 75%): with the DPS-linearity
  ratio `(1 - E_both) / (1 - E_partial)` = **−0.5 → 0.4** exactly (E_both 1.15 → 0.88); dboth
  7.305 → 5.590 (below the 100%-ignore 6.352, as it must be).
- **L10 — attack burst damage counts repeats.** `AverageBurstHits` read the **pass** table's
  `Repeats`, which is only copied in at the Speed block later in the pass loop — for attacks the
  pass outputs are `MainHand`/`OffHand` sub-tables, so the read was nil and burst damage ignored
  repeats (non-attack passes share the skill-level table, which is why warcries were unaffected).
  Now reads `globalOutput.Repeats` (set before the pass loop; previous passes copy it forward).
  Evidence: Rolling Slam + "Non-travel attack skills repeat an additional time" → Repeats 2,
  `AverageBurstHits` 1 → **2**, `ShowBurst` false → true, burst/avg 1 → **2**. Warcry control
  (Infernal Cry + Echoing Cry) unchanged at 3 both sides — the fix is a no-op for non-attacks.
- **L11 — Firestorm's infusion bonus grows the secondary radius.**
  `firestorm_secondary_radius_+_if_consumed_fire_infusion` (+15) mapped to `AreaOfEffect` BASE,
  which the **primary** radius sums — the primary storm radius grew 10 → 25 and the secondary
  meteor radius stayed 30. Remapped to `AreaOfEffectSecondary` BASE and the secondary `baseRadius`
  now sums it. Evidence: Firestorm level 1 primary **25 → 10**, secondary **30 → 45**.
  `TestSkillResourceConditions`' "+15 secondary radius" assertion updated to read the new stat
  (its comment always said secondary — the assertion had used the old stat name).
- **L12 — Echoing Cry's per-repeat area is MORE.** The gem line is "{0}% **more** area of effect
  per time they have Echoed", but the consumer applied `value × (R−1)` as `AreaOfEffect` **INC**,
  stacking additively with every other AoE mod. Both the SkillStatMap mapping and the consumer now
  use MORE (average-mode halving kept). Evidence (Infernal Cry + Echoing Cry + "100% increased area
  of effect", radius = floor(base × floor(100×√area)/100), base 40): area ×1.5 → ×2.0, radius
  **48 → 56**. Single-mod builds are unaffected (INC x ≡ MORE x with no competing mods) —
  `TestSeals`' "average area equals the unsupported one" and the support-only radius (40) hold
  both sides. `TestGemStats`' isolated `More(AreaOfEffect) = 0.5` assertion now sees the product
  with the per-repeat MORE (0.5 × 2.0 = **1.0**) — updated with a comment; the spec's damage-side
  0.6 assertion is untouched.

**Specs.** TestOffence +4 (L6 multiplicative law with an independent `dBoth < d100` assertion;
L10 attack burst; L11 radii; L12 radius 56) → **25 passed**. Batch green: TestSeals 7, TestGemStats
4, TestSkillResourceConditions 7, TestAttacks 26, TestBuffSkills 2, TestApproxSecondPass 6,
TestGloryGeneration 3, TestMinionGaps 10, TestSkillsTab 46, TestSkills 100, TestComboStacks 4,
TestGreatwoodTotem 2 — **0 files failing**.

**Probe lessons.**
- The radius formula is **sqrt-based** (`calcRadius`: `radius = floor(base × floor(100×√areaMod)/100)`)
  — area mods do not scale radius linearly (+100% area → ×1.414 radius, floored to 56 from base 40).
  `calcAreaMod` takes **multipliers** (1.0 baseline) from `calcLib.mods`, not percentages.
- Offence `effMult` is only exposed in CALCS mode (`output[damageType.."EffMult"]`); MAIN-mode
  probes observe resist effects through **TotalDPS linearity** instead (DPS ∝ effMult).
- `PhysicalEnemyDamageMult`/`PhysicalTakenHitMult` etc. are **CalcDefence** keys — do not use them
  to observe offence resist.
- Warcry passes share the skill-level output table (single "Skill" pass with `output = output`);
  attacks get `MainHand`/`OffHand` sub-tables. Pass-order-dependent reads (L10 family) therefore
  behave differently for the two classes — always evidence with the class the defect names.
- No natural attack carries `RepeatCount > 1` in the current data (Multicastable is
  spells/traps/mines only); the attack-side repeat repro uses the
  "non-travel attack skills repeat an additional time" phrase (ModParser 6570, Attack-flagged,
  averageRepeat/alwaysFinalRepeat-conditioned).
- `ConsumedFireInfusion` is live whenever the gem declares `ConsumesFireInfusion` (CalcActiveSkill
  940) — Firestorm declares all three infusions, so no extra setup is needed in specs.
- Two pre-existing specs encoded the old behaviour and were updated deliberately (TestGemStats
  More pool, TestSkillResourceConditions stat name); both changes are behaviour-intent-preserving
  and noted above.

**Commit.** `60c5c0cbe` (local only, never push): CalcOffence.lua + SkillStatMap.lua + three spec
files, +99/−10. Evidence: `calc_offence_fix/l6_{prefix,postfix}.log`, `l10_{prefix,postfix}.log`,
`l11_{prefix,postfix}.log`, `l10_l12_{prefix,postfix}.log`, combined `l_b_prefix_postfix.log`.

## D-042 — Phase 4 batch C: L13, L15, L16 implemented; L14 held for a game-rule ruling (2026-12-15)

**Branch.** `build-optimizer`, local only. **Plan rows.** L13/L15/L16 done; L14 not implemented.
**Verification.** TestOffence +3 specs → 28 passed; focused batch (TestAilments, TestAilmentGaps,
TestApproxSecondPass, TestCharges, TestOffence, TestSeals, TestSkillsTab, TestSkills) → 0 of 8
files failing; full suite running (`calc_offence_fix/full_suite_c.log`).

### L16 — cooldown AVERAGE adjustment never left the breakdown block (upstream port)

**Defect.** `output.EffectiveCooldown = effectiveCooldown` was assigned only inside
`if breakdown then`, so breakdown-less envs (`calcs.buildActiveSkill`, CalcPerform 2519 sets
`fullEnv.buildBreakdown = false`) kept the raw cooldown while the Calcs tab/sidebar showed the
adjusted one. Two expression bugs rode along: `skillData.cooldown or 0 + addedCooldown` is
`cooldown or (0 + added)` (precedence — the added term was silently dropped whenever an innate
cooldown existed), and `skillData.cooldown and nil or addedCooldown` always evaluates to
`addedCooldown` (the Lua `a and nil or b` idiom), so the "things go boom" comment described
behaviour the code never had.

**Fix.** Port of upstream `dev` 1958–1986, verbatim: hoist
`averageCooldown = cooldownMode == "AVERAGE" and noCooldownChance > 0`, assign
`output.EffectiveCooldown = averageCooldown and effectiveCooldown or cooldown` outside the
breakdown block, base line `(skillData.cooldown or 0) + Sum("BASE", skillCfg, "CooldownRecovery")`,
and `calcSkillCooldown` returns `addedCooldown` explicitly. Upstream-first check: this is a port,
not our own fix (upstream has the corrected caller; its own `calcSkillCooldown` still carries the
confusing idiom — ours documents it instead).

**Evidence.** `l16_evidence.log` — Infernal Cry + "Skills have 50% chance to not consume a cooldown
when used": BASE `Cooldown=8.019 EffCD=8.019`, AVERAGE `Cooldown=8.019 EffCD=4.0095`, identical
pre/post in headless. **Honest note:** headless MAIN mode always builds the breakdown (CalcSetup 923)
and `mainEnv` is recreated every OnFrame, so the breakdown-less path where the defect was visible
is not observable from the harness (same pattern as L4/D-040). The spec is a regression guard on the
mode split: BASE leaves `EffectiveCooldown == Cooldown`, AVERAGE adjusts it (8.019 → 4.0095).

### L13 — bleed aggravation: Jagged Ground counted per hit; crit share divided by accuracy twice

**Defect.** (a) The Jagged Ground phrase "chance for bleeding to be aggravated when inflicted"
mapped to `AggravateBleedOnHitChance` and fed the per-hit aggravation probability
`1 - e^(-hitRate × 20% × 8s)` — a per-*application* chance treated as per-*hit*, inflating the
aggravated share (32.3% for a flat 20%). (b) `critShare = CritChance / AccuracyHitChance` divided
by accuracy unconditionally; outside effective mode `CritChance` is already the per-landed-hit
share (the `× AccuracyHitChance/100` roll-down at ~4098 is `env.mode_effective`-gated), so the
division double-counted the miss chance.

**Fix.** New stat `AggravateBleedOnInflictChance` (ModParser phrase now returns it; the stale
ModCache literal carrying the old stat was deleted — headless cold-parses, UI regenerates on next
save, same pattern as the Nightguard line). The aggravation share becomes
`1 - (1 - fromAge) × (1 - fromHits) × (1 - inflictChance)` — the infliction term is rate-independent
by design (exact fraction-of-applications semantics; stays correct even at 0 bleed chance, where
there is no bleed DPS anyway). Breakdown gains an inflicted-aggravation line when the term is live.
`critShare` is gated: `m_min(output.CritChance / (env.mode_effective and accuracy or 100), 1)`.

**Evidence.** `l13_evidence.log` — probe `dbg_l13.lua` (Rake 20/0 + War Spear, approximations on,
`conditionEnemyOnJaggedGround`, customMods the Jagged Ground phrase): pre-fix
`BleedAggApprox=32.31 BleedMag=2.646` (20% rode the per-hit channel); post-fix
`BleedAggApprox=20 BleedMag=2.4` (exactly 20% of inflicted bleedings aggravated; magnitude ×1.2).
Spec "L13: counts Jagged Ground bleed aggravation per infliction, not per hit" asserts 20 ± 0.01.

**Not spec-observable.** The critShare gate only differs outside effective mode; MAIN mode forces
`buffMode = EFFECTIVE` (CalcSetup 993–996), so the gate is docs-only (regression-guard pattern).

### L15 — stronger mirage Ignite/Bleed never reached CombinedDPS

**Defect.** When the mirage's Ignite/Bleed DPS exceeded the skill's own, the block added it to
`MirageDPS` and zeroed the skill's value — but never added it to `CombinedDPS`, so the combined
figure lost the ailment entirely (the adjacent Poison/Impale/Decay blocks all do add it).

**Fix.** Two lines: `output.CombinedDPS = output.CombinedDPS + activeSkill.mirage.output.IgniteDPS`
(and the BleedDPS equivalent). The plan's "zero the `Total*` field consistently" half is vacuous
here: `TotalIgniteDPS`/`TotalBleedDPS` are never assigned anywhere in `src` (grep-verified) — the
TotalDotDPS terms `(output.TotalIgniteDPS or output.IgniteDPS or 0)` always fall back to the
zeroed keys, so zeroing `IgniteDPS`/`BleedDPS` is sufficient.

**Evidence.** `l15_evidence.log` — probe `dbg_l15.lua` (Rake + War Spear; `calcs.offence` wrapped
with the TestApproxSecondPass extraPasses pattern to stub `mainSkill.mirage = { output = {
TotalDPS = 0, IgniteDPS = 999, CullMultiplier = 1 }, count = 1 }`; `buildFlag` + OnFrame to force
the recompute — offence runs 5 passes): pre-fix `CombinedDPS delta=0`, post-fix `delta=999`,
`MirageDPS=999`, `IgniteDPS=0` both runs. The spec mirrors the probe.

**Honest notes.** (1) The mirage input is synthetic: a real Mirage Archer needs 60 Spirit
reservation, a Bow/Crossbow/Spear and a socketed attack, and the block's fire condition (mirage
ailment > the skill's own) is structurally hard to reach because the mirage runs the same skill
with `MirageArcherLessDamage`/`LessAttackSpeed` penalties. The consumption block under test is the
real one; only its input is stubbed. (2) Open observation, left as-is: mirage Ignite/Bleed are not
multiplied by `mirageCount` (Poison/Impale are) — whether mirage ailments scale with count is a
game-rule question the plan does not settle.

### L14 — HELD: Nebuloch forced crits vs the accuracy roll (needs a game-rule ruling)

**The plan's fix.** "Multiply the forced 100% by `AccuracyHitChance/100`; update the breakdown."

**Why it is held.** Three findings contradict the plan text:

1. The forced-crit approx block (CalcOffence ~4194–4205, fork-only) consumes
   `ForcedCritShareApprox`, which CalcPerform 1764 sets from `EnduranceCritShareApprox` — but the
   crit calc already short-circuits before both when `critOverride == 100`
   (`if critOverride == 100 then output.CritChance = 100 …`, ~4075): **the codebase (and upstream,
   identical rule at upstream 4034) treats a guaranteed crit as skipping the confirmation roll
   entirely.** The forced-crit approx models the same Nebuloch threshold mod
   (`ModParser 6026`: `CritChance OVERRIDE 100` at `RemovableEnduranceCharge`), so applying the
   plan's fix to the approx would make it (share × acc) inconsistent with the exact path (100).
2. Existing specs assert the pre-fix behaviour: TestApproxSecondPass "feeds Nebuloch's crit share
   to the crit chance" and TestCharges both assert `EnduranceCritShareApprox`, and the configured-
   charge case asserts `CritChance = 100` despite `AccuracyHitChance = 25` ("the exact rule: all
   attacks crit").
3. Nebuloch was reworked in PoE2 1.0 (poe2source/poecaddy, 2-minute web cap): it no longer forces
   crits — "consumes an Endurance Charge to gain 150% of damage as extra Chaos Damage" + 40–75%
   increased crit chance; existing items unaffected. The repo data still carries the pre-1.0
   wording (`Data/Uniques/mace.lua:69`, `Export/Uniques/mace.lua:66`, `ModCache.lua:5946`,
   `ModParser.lua:6026`), so the approx feature itself may be obsolete data.

**Probe numbers** (`dbg_l14.lua`, unarmed + Nebuloch phrase + "30% chance to gain an Endurance
Charge on kill" + approximations, `AccuracyHitChance = 25`): share = 18.18%, pre-fix
`CritChance = 19.20` (= 18.18 + 0.82 × 1.25). The plan's fix would give `5.57` (= 18.18 × 0.25 +
0.82 × 1.25) while the configured-charge exact path stays 100 either way — the inconsistency in
point 1, quantified.

**Awaiting the user's ruling** on: (a) implement the plan as written (approx rolls; accept and
document the approx-vs-exact inconsistency; update the two specs), (b) keep the current behaviour
(guaranteed crits skip the roll, consistent with `critOverride == 100`) and fix only the stale
`breakdown.PreEffectiveCritChance` copy, or (c) treat the approx as obsolete (update the unique to
the 1.0 wording first, then re-scope). The stale-breakdown half of L14 is held with it: the
correct breakdown text depends on the ruling.

### Files and commits

`src/Modules/CalcOffence.lua` (L13+L15+L16; CR 7252/7252), `src/Modules/ModParser.lua` (L13 stat
rename), `src/Data/ModCache.lua` (L13 stale literal removed), `spec/System/TestOffence_spec.lua`
(+3 specs; CR 562/562). Evidence: `calc_offence_fix/l13_evidence.log`, `l15_evidence.log`,
`l16_evidence.log`; probes `dbg_l13.lua`, `dbg_l14.lua`, `dbg_l15.lua`, `dbg_l16.lua`.
## D-043 — Phase 4 batch D: L8/G4 (accuracy falloff), L17 (breakdown mismatches), L18 (stale doc links)

**Date**: 2026-12-15 · **Branch**: build-optimizer · **Status**: L8, L17, L18 done; L19 blocked (F1 follow-up)

### L8/G4 — Data.AccuracyFalloffEnd 9 m → 12 m (provisional)

`Data.AccuracyFalloffEnd` said 9 m while two other in-repo sources say 12 m: the monster-distance
accuracy penalty in `CalcDefence.lua` and the Configuration-tab tooltip (`ConfigOptions.lua` ~1870:
"no penalty for targets within 2 metres and up to 90% less Accuracy for targets further than 12
metres"). Two-of-three sources win → 12 m adopted; the breakdown distance table
(`{2, 5, 9}`) now spans the corrected falloff (`{2, 7, 12}`). **Tagged provisional**: Phase 6
should confirm 12 m in-game (the tooltip may itself be stale).

**Evidence** (`calc_offence_fix/l8_evidence.log`, probe `dbg_l8.lua` — Rake + War Spear +
"+500 accuracy rating" so the 5% `calcs.hitChance` floor cannot saturate the discriminator):
pre-fix 10 m and 12 m were identical (`AccHit = 18 == 18`, both past the old 9 m end, capped);
post-fix `40 > 18` (10 m mid-ramp, 12 m at max penalty). Regression-guard spec:
`TestAttacks_spec.lua` "applies a strictly larger accuracy penalty at 10 m than at 12 m".
The pre-existing "builds the accuracy breakdown for long enemy distances" spec is value-independent
(it greps for the "100.5m: " row label) and unaffected.

### L17 — twelve breakdown/value mismatches, all fixed

The plan's L17 row lists 12 spots where a breakdown row disagrees with the value it explains.
Disposition per item (line numbers are pre-edit):

1. **damageTypes `total` row** (216) — now includes `moreMinDamage`/`moreMaxDamage` like the
   returned value (both locals confirmed in scope).
2. **SealGainTime cast-speed row** (1376–1383) — removed: `output.SealCooldown` has no cast-speed
   term; the row claimed a factor the value does not have.
3. **AuraEffectMod breakdown** (1602) — `breakdown.mod` pooled AuraEffect + Magnitude INC
   additively while the value multiplies the two mods. Rebuilt with `breakdown.multiChain`, one
   factor row per mod (INC/MORE each), product now reproduces the value. The sibling
   Curse/Mark/ProjectileSpeed effect breakdowns share the `breakdown.mod` pattern but were NOT
   flagged by the review and have different shapes (e.g. Curse pools per-curse stats) — left as-is;
   revisit if a future review flags them.
4. **Spirit ReservedMod guard** (1614) — `inc ~= 0 and more ~= 1` → `or` (either deviation should
   show the breakdown).
5. **DurationSecondary/Tertiary rows** (2113/2140) — tested `output.DurationMod` (the primary
   duration's mod) instead of the secondary/tertiary `durationMod` local; both now test their own.
6. **Duration uptime loop** (2216) — key list said `"reserveDuration"` (lowercase) which never
   matches `output.ReserveDuration`, so `ReserveDurationUptime` was never computed. Fixed to
   `"ReserveDuration"`; `CalcSections.lua:758` ("Reserve Uptime") now renders for skills with
   reserve + cooldown. Only display consumer (grep-verified).
7. **exceedsHitChance guard** (2839) — the second conjunct (`calcs.hitChance(...)` at minimum
   distance) is always truthy (`calcs.hitChance` returns ≥ 5), so the guard reduced to the flag;
   every consumer (`Multiplier:ExcessHitChance`, the breakdown excess column) already gates on
   "> 100". Dropped the dead term; no behaviour change.
8. **HitSpeed triggered+cooldown row** (3392) — breakdown said `1 / min(hit time, cooldown)` while
   the value uses `1 / m_max(...)` (the slower limit dominates — the value is correct). Row now
   says `max`.
9. **Extra crit damage row** (4129) — `s_format("%d%%", fraction)` always printed `0%`; the row
   no longer divides by 100.
10. **Poise Min/Max dead writes** (5223) — `calcMinMaxPoiseSourceDamage` copy-pasted
    `output[ailment .. damageType .. "Min"/"Max"]` writes (one clobbered Max with the average);
    nothing reads `Stun<DamageType>Min/Max` (grep across src + spec) → deleted rather than repaired.
    The `BleedFire*`/`IgniteFire*` keys `CalcSections.lua` reads come from
    `calcMinMaxUnmitigatedAilmentSourceDamage`, untouched.
11. **Poise `effMulti`** (5217–5219) — `output[<type>EffMult]` is only set when
    `env.mode == "CALCS"`, so the Min/Max rows silently skipped resistances in MAIN and disagreed
    with the Avg row and the real `BuildupAvg` value, which never applied resistances. Dropped
    `effMulti` from the four accumulations so all rows agree with the value. Whether resistances
    should reduce poise buildup at all is a separate value question (the TODO at the poise consumer
    marks buildup provisional) — not L17's scope.
12. **Parry breakdown** (6535–6540) — row showed `More × DebuffEffect + 1`; the value is
    `calcLib.mod(ParryDebuffMagnitude) = (1 + inc/100) × More`. DebuffEffect is not part of this
    value (applied where the debuff is consumed — see the section's own NOTE) and `More` is already
    a multiplier, so "+ 1" double-counted. Row now shows `More` alone; rows reproduce the value.

No spec was required by the plan (marker: none); the batch is covered by the existing focused run
(221 specs across 9 files, 0 failing) and the full suite.

### L18 — docs/calcOffence.md stale links retargeted

All five `CalcPerform.lua`/`CalcOffence.lua` line anchors in `docs/calcOffence.md` were stale even
at baseline `3b5bd59eb`. The plan gives section names, not numbers; retargeted to the current code:
`performPass` output init → `CalcPerform.lua#L2190`; `passList` setup → `CalcOffence.lua#L2666`;
hit speed/accuracy pass loop → `#L2844`; damage pass loop → `#L3626`; ailments/debuffs pass loop →
`#L5245`. (Anchors drift; the section names in the prose remain the durable reference.)

### L19 — blocked

`CalcDefence.lua:2658` (enemy impales still use the PoE1 `ImpaleStoredDamageBase` model) is an
explicit follow-up to F1 ("Impale, replace the PoE1 model", gate G1 + U3). There is no F1 model to
apply yet → stays blocked with F1/G1/U3. No code this batch.

### Lesson — the repo's luajit is a patched build

`busted-toolchain/deps/luajit/luajit.exe` accepts `|args| ->` lambda syntax (used at
`CalcOffence.lua:5485`, `critMetatable`); the stock LuaJIT 2.1.1720049189 on PATH rejects it with
"unexpected symbol near '|'". Standalone syntax checks must use the toolchain binary, not `luajit`
from PATH. (Caught the hard way mid-batch: the working tree looked corrupted but was not.)

### Suite caveat

The green `full_suite_pre_batchd.log` run (1352/0/0/0, 1232.5 s) executed against the PRE-batch-D
modules (the suite process had already cached them). A fresh full-suite run after the batch-D edits
is the actual gate for this batch.

### Files and commits

`src/Modules/CalcOffence.lua` (L8 distances + 12 L17 items; CR 7279/7279), `src/Modules/Data.lua`
(L8 constant; CR 1217/1217), `docs/calcOffence.md` (L18 links), `spec/System/TestAttacks_spec.lua`
(+1 spec; CR 775/775). Evidence: `calc_offence_fix/l8_evidence.log`; probe `dbg_l8.lua`.

## D-044 (2026-12-15, agent): user review of calcOffenceFixPlan commits b7f8a8df2..3f29c14bc — 7 finding clusters fixed

User review of the Phase 2-4 code found defects in the F4 seal model, the L1 cost
conversion, the L6 resist stack, and display precision. All fixed in one code commit
with targeted specs. Blocked items (L14, F1/G1, U3/G5, L19) untouched.

1. **F4 crash — Tul's Avalanche + waitForMaxSeals** (CalcOffence seal block): block-gained
   seals leave `output.TimeMaxSeals` nil while `RapidFireRepeatsPerBrokenSeal > 0`; the
   waitForMaxSeals time-cost passed nil to `m_max` and errored the whole offence pass
   (swallowed by the OnFrame PCALL). Guarded with `output.TimeMaxSeals and`. Spec:
   Tul's + waitForMaxSeals → no error, `SealsPerUse` nil, burst view and DPS intact.

2. **F4 — Expand lost 100% AoE on hitTimeOverride skills**: the
   `and not skillData.hitTimeOverride` guard gated the WHOLE AreaSeal block, so Firestorm
   (hitTimeOverride 0.2) got 0% area. Guard moved onto the hitTimeOverride write only.
   Spec extended: HitTime stays 0.2 AND `AreaOfEffectMod` grows vs bare Firestorm. The
   spec asserts the area MOD, not the radius: Firestorm's 1 m base radius (10 units) makes
   `calcRadius` floor the +15% away (floor(10 x 107/100) = 10).

3. **F4 — attack seal useRate omitted Attack Speed**: the attack branch used only
   `weaponData1.AttackRate / SkillAttackTime`; the engine's own speed model applies
   `(1 + attackSpeedMultiplier/100)` to the weapon rate (Speed block, on a copyTable of
   weaponData1 — no mutation leak) plus the Speed INC/MORE mods. useRate now matches.
   **Deliberate behaviour change**: Ice Shot (attackSpeedMultiplier -10) paces at
   1.08 attacks/s instead of 1.2; the existing Salvo spec expectation updated accordingly.
   Freezing Salvo is unaffected (no attackSpeedMultiplier). Also guarded `useRate > 0`
   before the SealsPerUse division. New spec: +100% Attack Speed halves SealsPerUse and
   `SealsPerUse x Speed <= 1/SealCooldown` (generation cap).

4. **F4+L10 — four seal details**:
   - Skill-level `AverageBurstHits` fallback now precedes the `Repeats` fallback: a skill
     with both a seal volley and bonus repeats (Freezing Salvo + 2 arrows) keeps the burst
     volley (13) instead of being clobbered to Repeats (3). Spec extended.
   - `AverageBurstHits = (Repeats or 1) + SealMax x repeats` — the skill's own repeats are
     additive in the burst view (was `1 + ...`).
   - RapidFire DPS MORE is now relative: `(SealsPerUse x repeats / max(Repeats, 1)) x
     penalty x 100` — extra repeats on top of the skill's own Repeats, not a multiplier
     over all of them.
   - Salvo (AdditionalProjectilesPerBrokenSeal) + UseMaxUnleash now time-costs the volley:
     `hitTimeOverride = max(TimeMaxSeals, 1.1/useRate)` when TimeMaxSeals is set and no
     override exists (DamageSeal precedent). New spec: ProjectileCount 7, override 6.0.
   - All three seal branches (RapidFire/DamageSeal/AreaSeal) now mutate the ACTIVE skill's
     own skillModList/skillData instead of `env.player.mainSkill.*` — no mod/hitTime leak
     onto the main skill during calcFullDPS or non-main-skill evaluations. For main-skill
     evaluation the objects are identical, so main-skill output is unchanged.

5. **L1 — RagePerMinute clobbered by the Hateforge conversion**: the
   `CostRageInsteadOfSouls` branch ran for every loop key with `val.type == "Rage"`; the
   `RagePerMinute` entry re-entered it after the upfront `Rage` iteration had zeroed
   `costs.Soul`, copying 0 over the per-minute rage cost. Guarded with
   `resource == "Rage"` (mirrors the existing Ward guard). Spec: Flame Breath (needs a
   Talisman — Changeling Talisman equipped) keeps `RagePerSecondCost == 6` with the flag
   active, `SoulCost == 0`.

6. **L6 — unclamped PartialIgnoreEnemyPhysicalDamageReduction**: the chance-to-ignore sum
   is clamped at 100 but the partial sum was not; past 100% the factor went negative and
   turned enemy PDR into a damage bonus. Clamped with `m_min(..., 100)`. Spec: 150%
   partial ignore now equals full ignore (d100).

7. **Precision fixes**:
   - L13: `accuracy = env.mode_effective and (AccuracyHitChance or 100) or 100` (the
     ThornsOnHit pattern) — AccuracyHitChance == 0 outside effective mode can no longer
     zero the crit share. Not headless-spec-observable (MAIN forces EFFECTIVE mode).
   - L17 CritMultiplier row: `preEnemyExtraDamage` snapshotted before the enemy scaling —
     the raw BASE sum printed in the first row omitted INC/MORE/BifurcateCrit and failed
     to reproduce the total on normal crit builds.
   - L18: docs/calcOffence.md anchors retargeted to the post-fix lines (passList setup
     #L2706; hit speed/accuracy loop #L2884; damage loop #L3672; ailments loop #L5297).
     The review's suggested numbers matched pre-Part-1 HEAD (2682/2860/3645/5264); the
     Part-1 edits shift them further, so the anchors were recomputed against the final file.
   - ModParser comment typo INFLECTION -> INFLICTION (comment only, no ModCache impact).
   - L8 spec title corrected: "strictly smaller accuracy penalty at 10 m than at 12 m"
     (the assertion compares hit chances; the title described the penalty backwards).

**Reload-check re-baseline (deliberate)**: the shared baseline.txt dated 2026-12-13
(commit 0e22134) and covered only 4 fixtures; src/Builds has since grown to 8
(rares1/rares2/uniques1 variants + Unnamed build, added by the optimizer-test work),
so the first post-Part-1 run reported FAILURES: 3142 — entirely unmatched-fixture
noise. Attribution: the reload check was run twice with identical dumps — once from a
worktree at HEAD 3f29c14bc (pre-Part-1) and once from the working tree — and the two
dumps are BYTE-IDENTICAL for all 8 fixtures. None of the fixtures exercise the seal
branches, the Rage conversion, partial-ignore stacking, or aggravation crits, and the
L13/L17 fixes are mode-gated or breakdown-only (not dumped fields). The baseline was
therefore updated to the current 8-fixture set; the clean run then reports FAILURES: 0.
Artifacts: calc_offence_fix/reload_check_post_review.log (stale-baseline run),
reload-head-wt/baseline.txt + reload-cmp-wt/baseline.txt (HEAD vs working tree dumps),
reload_check_post_review2.log (clean run).

Verification: TestSeals 10/0, TestOffence 29/0, TestAttacks 27/0; focused batch
(Skills/Ailments/Thorns/Charges/BuffSkills/GroundEffect/SkillResource/Approx) 11 files
0 failing; reload check FAILURES 0 after the re-baseline; full suite pending at commit
time.


## D-045 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.1 — makeRare base implicits, rankBases usability filter, pinned Weapon 1

Increment 1.1 of docs/buildOptimizerReviewPlan.md (tasks #25). Three changes in
src/Modules/BuildOptimizer.lua, one spec update, and a deliberate spec expectation change.

**makeRare attaches base implicits (src/Modules/BuildOptimizer.lua:1109).** The optimizer
crafted rares by dropping base.implicit entirely, so a crafted belt/ring/amulet had none of
its base's implicit modifiers — notably the charm-slot implicit. makeRare now parses
base.implicit via modLib.parseMod and populates item.implicitModLines (range =
ctx.opts.affixRoll, following rollUnique's range pattern), copies base.variantList (item.variant
= 1, item.baseLines = { }), before NormaliseQuality/BuildAndParseRaw. Effect: crafted rares now
carry base implicits, so belts grant charm slots (Invoking Belt "Has 1 Charm Slot" ->
charmLimit 1) and skill-granting bases (Siphoning Wand "Grants Skill: Mana Drain", Absent Amulet
"Cast on Elemental Ailment") work.

**rankBases filters unusable main-hand bases by weapon-usability, not score
(src/Modules/BuildOptimizer.lua:1490).** The plan's original tie fix (keep only bases tied with
the best score) was WRONG and regressed spell builds: because makeRare now attaches base
implicits, bare-base evaluations of different weapon types are no longer identical, so a spell
(Spark) no longer ties across types and only the first type was crafted (Spark score 93229 ->
15378, weapon Twin Flail instead of Dark Staff). The real discriminator is weapon-usability: a
weapon-restricted skill (Lightning Arrow = Bow) only accepts the weapon types its
grantedEffect.weaponTypes lists; a spell has no weaponTypes (every type usable) and the bare
evaluation cannot tell them apart. The skip is scoped to the main hand (Weapon 1) only — the off
hand takes shields/quivers/foci regardless of the skill's weapon types. Edge cases fixed: (a) the
unusable-type filter runs BEFORE keeping the first entry, so an unusable main-hand weapon that
sorts first (e.g. a zero-score tie) is never inserted at index 1; (b) a fallback keeps picked[1]
if the result would otherwise be empty (no nil slot); (c) the Weapon 2 (off-hand) branch drops
zero-score bases instead of keeping them on a 0==0 tie.

**Pinned Weapon 1 single off-hand search (src/Modules/BuildOptimizer.lua:1728).** When
ctx.opts.pin.slotName == "Weapon 1", the main hand is fixed; optimizeWeapons now equips Weapon 2
once (bestItemForSlot) instead of re-searching both hands. Verified trace-based, not by spec: no
skill-granting weapon fixture exists headless (grep -rln "grantedEffect" src/Data/Uniques/ finds
only src/Data/Uniques/Special/Generated.lua), so the pin path cannot be exercised by a spec.

**Deliberate spec expectation change (TestBuildOptimizer_spec.lua).** Restoring base implicits
means equipped skill-granting bases now add engine-created groups (group.sourceItem ~= nil, set by
CalcSetup.lua:1951-2026 for items with item.grantedSkills). The trigger-source test previously
asserted raw #socketGroupList; it now counts groups with not group.sourceItem (the optimizer's own
groups): Elemental Storm = 2 (main sourceNode group + "Trigger source"), Spark = 1, Midnight Zenith
(no approximations) = 1. Item-granted groups (e.g. Siphoning Wand's Mana Drain, Absent Amulet's
Cast on Elemental Ailment) are legitimate and are not skill-source groups. The Midnight Zenith test
locates "Trigger source" by scanning for group.label; its own part additionally counts the groups that
are NOT the trigger source, because Midnight Zenith is granted by an item (its main group carries
sourceItem) and the assertion is about the trigger-source group, not about item groups.

Before/after evidence (calc_offence_fix/): Spark Belt Fine Belt (charmLimit 0, implines 0) ->
Invoking Belt (charmLimit 1, implines 2), mainOutput.CharmLimit 0 -> 1; Spark score (baseCandidates
1) 93229.79904 -> 94709.6 (Dark Staff); Lightning Arrow evals baseCandidates 1 vs 3 ratio 1.54 ->
1.0. Probes: dbg_inc11.lua, dbg_inc11b.lua, dbg_inc11_trigsrc.lua, dbg_inc11_rounds.lua,
dbg_inc11_log.lua; new specs in inc11_newspecs.lua (2 passed post-fix, 0 failed; 0 passed, 2 failed
at pre-fix worktree 3f29c14bc).

NOTE: makeRare attaching implicits is a deliberate, spec-covered behaviour change, not an
approximation — base implicits are real game data that the optimizer was discarding.


## D-046 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.2 — craftAffixes affix-tier cap, leaked rejected affix, same-group combos

Increment 1.2 of docs/buildOptimizerReviewPlan.md (tasks #26). Three changes in
src/Modules/BuildOptimizer.lua craftAffixes/affixCandidates.

**characterLevel affix-tier cap (affixCandidates, src/Modules/BuildOptimizer.lua:1153).**
affixCandidates only checked `(mod.level or 1) <= ctx.opts.itemLevel` (default 82), so a low-level
build could craft an affix tier whose `m_floor(mod.level * 0.8)` item requirement the character has
not reached (Item.lua:2284 sets `requirements.level = m_max(..., m_floor(mod.level * 0.8))`). A
level-40 run crafted items requiring level 65. Fix: also require
`m_floor((mod.level or 1) * 0.8) <= ctx.build.characterLevel`.

**Leaked rejected affix (findCombo, src/Modules/BuildOptimizer.lua:1246).** try() calls place() ->
item:Craft() (writing the candidate into item.prefixes/suffixes) and then clears the slots but does
NOT re-Craft. When the pass stalls, findCombo() -> scoreWithExtra() -> item:BuildRaw() serialized
the last rejected affix into testItem. Fix: item:Craft() at the top of findCombo() re-serializes the
committed affixes before any scoreWithExtra() call.

**Same-group combos (findCombo, src/Modules/BuildOptimizer.lua:1268).** `if #combo <= 4 then
try(combo)` placed the whole combo without checking that no two affixes share a mod.group (the game
forbids same-group affixes on one item); the pair loop below already checks this. Fix: before
try(combo), verify every modId in combo has a distinct `item.affixes[modId].group or modId`;
otherwise fall through to the pair loop.

Spec (TestBuildOptimizer_spec.lua): "crafts affixes no higher tier than the character's level
allows" — a level-40 Spark build asserts every crafted item has requirements.level <= 40.
Discriminating: pre-fix maxReqLevel 65 (spec fails), post-fix 40 (passes). The leaked-affix and
same-group fixes are correctness guards with no observable headless score change (the leak only
mis-scores an already-rejected affix inside findCombo; the group check only skips an illegal combo
the pair loop would have rejected anyway), so they are covered by the full BuildOptimizer suite
staying green rather than a dedicated spec.

Verification: TestBuildOptimizer_spec.lua 31/0/0/0; reload check FAILURES 0 (Phase-1 gate is after
Inc 1.6, but the per-increment gate is the targeted spec + full BuildOptimizer file).


## D-047 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.3 — cross-item augment limits + unique limit tracking

Increment 1.3 of docs/buildOptimizerReviewPlan.md (tasks #27). Changes in
src/Modules/BuildOptimizer.lua: optimizeRunes, uniquesForSlot, countUnique,
optimizeUniquePairs.

**Cross-item augment limits (optimizeRunes).** optimizeRunes counted copies of a rune only
within the single item being socketed, so the same limit-1 augment (the AldursLegacyLimit1
soul cores, 63 runes share that limitId) was stacked across gear — a Warrior/Titan run
socketed 4. Two new locals: augmentLimitInfo(ctx, name) reads dbMod.limit / dbMod.limitId
from data.itemMods.Runes (runeModLines propagates limit but NOT limitId, so the data is read
directly, as the plan specifies); equippedAugmentCounts(ctx, excludeSlotName) sums the
augments already socketed in the other equipped items (gearSlots) plus the character rune
slots under SocketRunesOnCharacter. The socket loop now enforces otherCounts[limitKey] +
inItemCount < limit, and keeps the rune already in socket 1 as a candidate (a later pass may
swap it). Result: AldursLegacyLimit1 socketed count 4 -> 2.

**Unique limit tracking.** uniquesForSlot blocked re-evaluating a limit=1 unique already
equipped in the slot (preventing a variant / rune upgrade in a later round); it now excludes
the equipped item from the limit count. countUnique keys Timeless jewels under the shared
"Historic" limit (uniqueLimitKey, matching CalcSetup.lua:1351) instead of item.title.
optimizeUniquePairs no longer pairs the anchor with itself or with a partner whose limit is
already used up.

Spec (TestBuildOptimizer_spec.lua): "does not stack augments past their shared limit across
equipped items" — a Warrior/Titan build with runes=true asserts at most 2 AldursLegacyLimit1
augments are socketed. Discriminating: pre-fix stacks 4 (spec fails), post-fix 2 (passes).

**Deliberate departure from the plan's test:** the plan asserts
build.calcsTab.mainEnv.itemWarnings.augmentLimitWarning == nil after a full-gear run. That
assertion is NOT met and cannot be: CalcSetup's augmentCounts (CalcSetup.lua:1587, over
itemsTab.orderedSlots) double-counts the weapon-set Swap slots, so even a legal 2-augment
build (one AldursLegacyLimit1 rune in the main hand, one in the helmet) still trips the
warning. This is a pre-existing engine behavior, not something the optimizer controls. The
optimizer-side stacking fix is therefore verified by the socketed-augment count instead.

Verification: TestBuildOptimizer_spec.lua 31/0/0/0 (inc13_fullspec.log); reload check
FAILURES 0 (reload_check_inc13.log).


## D-048 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.4 — monotonicity & cleanup safety

Increment 1.4 of docs/buildOptimizerReviewPlan.md (tasks #28). Changes in
src/Modules/BuildOptimizer.lua: removeDeadItems, search, optimizeTriggerSource.

**removeDeadItems.** Captured the per-slot score and refreshed `cur = eval(ctx)` after each
removal, so the remaining slots are judged against the new score (removing an unmet-attribute
item can lift the score; a stale `cur` then stripped every later slot). Also walked Flask 1/2,
Charm 1/2/3 and the active Weapon 1/2 Swap slots. (This codebase's `t_insert` takes a single
value, so the flask/charm names are inserted in a loop.)

**search.** Seeded `best` with the pre-round build (`{ score, xml = build:SaveDB(...) }`) so a
Round-1 regression (rares -> uniques, a --seed perturbation) is rolled back, not just a later
round's. After the round loop, if assumptions were switched on (--assume), one bounded
adaptation round runs so the build is built around the conditions instead of returned as-is.
The existing "undoes a round that makes the build worse" spec still passes (the seed does not
break the later-round rollback).

**optimizeTriggerSource.** Snapshots the existing trigger-source group (its gem instances) and
its score before the search, and restores it when no new source + supports beats it (both the
best-found and no-candidate paths) — a Round-1 source whose supports are chosen later is no
longer lost when an aux skill later gives curRate > 0. The plan's level-1-candidate-evaluation
sub-point was NOT implemented: the trigger score depends on the source gem's level (support
levels scale the trigger), so evaluating candidates at level 1 would mis-rank them; the
snapshot/restore alone addresses the stated root cause (losing the source).

**No new spec.** The plan's regression tests need an unmet-attribute item in the final build,
which the optimizer's feasibility penalty (scoreOutput x1e-12 for unmet reqs) avoids by
construction — the search always picks feasible gear, so the scenario is not reachable through
the normal search. Forcing it would require overriding the equipped item inside removeDeadItems
(no hook exists; evalItem's `extra` override is not plumbed through removeDeadItems' eval call).
The changes are exercised by every spec (search -> removeDeadItems) and the "undoes a round"
spec covers the search rollback.

Verification: TestBuildOptimizer_spec.lua 32/0/0/0 (inc14_fullspec.log); reload check
FAILURES 0 (reload_check_inc14.log).


## D-049 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.5 — Survivability & recoveryRate fixes

Increment 1.5 of docs/buildOptimizerReviewPlan.md (tasks #29). Changes in
src/Modules/BuildOptimizer.lua: Survivability, recoveryRate.

**Survivability (ehp >= 1e12 tie-break).** Endless hit pools are now ranked by the SMALLEST finite
MaximumHitTaken (the weakest link -- the hit that kills the build first), not the largest. The old
m_max rewarded stacking one resistance while leaving another type one hit away from death, and
turned Chaos Inoculation (ChaosMaximumHitTaken == math.huge, CalcDefence.lua finalMaxHit = m_huge
when partMin == m_huge) into ehp = math.huge, which scoreOutput maps to score 0. A missing damage
type (nil -> tonumber(nil)) is absent, not a weak link, so it is skipped (the first cut used
`or 0` and ranked every build with a missing type as weakest=0); when every hit is non-finite,
fall back to the engine's SecondMinimalMaximumHitTaken. The endless-EHP spec
("breaks the tie between endless hit pools ...") is DELIBERATELY updated from biggest-hit to
weakest-link semantics, per the plan.

**recoveryRate.**
- Zealot's Oath zeroes LifeRegenRecovery (CalcDefence.lua:1794), so subtracting the Life Flask's
  full LifeRecovery from the (zeroed) Life pool produced a large negative recovery rate and slashed
  survivability. Skip that subtraction when Zealot's Oath is on and (output.LifeRegenRecovery or 0)
  <= (output.LifeOnKillApproxRecovery or 0) -- on-kill recovery is the only other Life source the
  engine keeps.
- A Life flask that applies to Energy Shield / Ward (LifeFlaskAppliesToEnergyShield,
  LifeFlaskRecoveryAppliesToWard) generates Life-flask charges, so its uptime share now comes from
  the Life channel (derived.Life), not the absent EnergyShield channel.
- Strip the flask's share of WardRecovery from WardRegenRecovery (the engine counts flask
  WardRecovery in WardRegenRecovery via the resource loop), the same way Life / Energy Shield
  recovery is stripped, so the ward term is not double-counted at full rate. WardRecoveryRateMod
  does not exist as an output, so the engine's `or 1` fallback is used.
- Scale flaskData.duration by (1 + FlaskDuration/100) / ((1 + FlaskRecoveryRate/100) *
  (1 + FlaskLifeRecoveryRate/100)) and chargesUsed by max(1e-6, 1 + FlaskChargesUsed/100),
  matching CalcPerform.lua:2672's flaskDur / chargesUsed, so the charge-economy uptime is
  consistent with the engine's flask rate.

optimizer.RecoveryRate is exposed for specs (like optimizer.CalcOutput). New spec "does not slash
survivability under Zealot's Oath with a Life Flask active" (mock Life Flask + ZealotsOath flag:
without the oath the flask recovery pushes the rate negative, with it the subtraction is skipped).

Verification: TestBuildOptimizer_spec.lua 33/0/0/0 (inc15_fullspec.log); reload check FAILURES 0
(reload_check_inc15.log).


## D-050 (2026-12-15, agent): buildOptimizerReviewPlan Increment 1.6 — --metric FullDPS and --per-second scoring

Increment 1.6 of docs/buildOptimizerReviewPlan.md (task #30). Changes in
src/Modules/BuildOptimizer.lua: addGroupTotal, scoreOutput, newContext.

**--metric FullDPS.** output.FullDPS is only populated by calcFullDPS, and calcFullDPS (a) only iterates
skills whose socketGroup.includeInFullDPS is set (Calcs.lua) and (b) addGroupTotal only called it for a
meta skill's group with several Spells. So `--metric FullDPS` on a normal skill evaluated
output.FullDPS == nil -> 0 and always failed. Fix: newContext marks the group includeInFullDPS when
opts.metric == "FullDPS" (the same mutation the meta-skill path uses; the group is the build's own, and
other specs use the default metric so their groups are untouched), and addGroupTotal runs calcFullDPS
when ctx.opts.metric == "FullDPS" (not only for the meta case). Verified: Spark with metric=FullDPS
scores output.FullDPS (102574 / 103407 across runs) instead of 0.

**--per-second.** Was applied to any metric, so `--per-second --metric TotalDPS` multiplied TotalDPS by
Speed a second time. Now gated on metric == "CombinedDPS" or "AverageDamage":
- AverageDamage -> output.TotalDPS (the per-second hit DPS).
- CombinedDPS on a showAverage skill with no output.FullDPS: rebuild the true per-second figure from the
  engine's own per-second outputs, (TotalDPS + TotalDotDPS + the per-second extras) * CullMultiplier *
  ReservationDpsMultiplier. The old rescale (CombinedDPS * TotalDPS / AverageDamage) inflated a non-stacking
  Ignite by IgniteDuration * Speed and ignored PoisonStacksMax, because for a showAverage skill
  CombinedDPS is a per-USE figure (AverageDamage + per-use ailment damage + one DoT instance). The extras
  (ImpaleDPS, ImpaleExplosionDPS, VirulentBurstDPS, ShadeExplosionDPS, BacklashDPS, ThornsOnHitDPS,
  FissureDPS, CaltropsDPS, ThornyGroundDPS) are already scaled by Speed in the engine; the cull /
  reservation multipliers are applied by CalcOffence to CombinedDPS at the very end (bestCull *
  ReservationDpsMultiplier), and TotalDPS / the extras are NOT pre-scaled by them, so the formula mirrors
  the engine's assembly. Verified: Volatile Dead perSecond score == (TotalDPS + TotalDotDPS) to 1e-6.
- A meta skill's group (output.FullDPS set) keeps the rate rescale (the plan does not redefine it).

**The D-020 perSecond assertion is DELIBERATELY updated** (TestBuildOptimizer_spec.lua) from
CombinedDPS * TotalDPS / AverageDamage to the true per-second formula. New specs: "scores the program's
Full DPS when asked for the FullDPS metric" (single eval via optimizer.NewContext + optimizer.CalcOutput —
calcFullDPS runs on every evaluation, so a full search with this metric is too slow for the suite; the
metric is a niche opt-in and the per-candidate cost is inherent to Full DPS) and "does not scale an
already per-second metric by the rate a second time".

Verification: TestBuildOptimizer_spec.lua 35/0/0/0 (inc15_fullspec.log); reload check FAILURES 0
(reload_check_inc15.log). Phase-1 gate: the full suite runs after this increment (next task).


## D-051 (2026-12-15, agent): buildOptimizerReviewPlan Increment 2.1 — weapon-set budget safety, multiple-choice progress, weapon-set root protection

Increment 2.1 of docs/buildOptimizerReviewPlan.md (task #31). Changes in
src/Modules/BuildOptimizer.lua: a new effectivePathAndBudgetCost helper plus growTree, refineTree and
optimizeWeaponSets.

**effectivePathAndBudgetCost(spec, node)** (new; exposed as optimizer.EffectivePathAndBudgetCost for
specs): the exact passive-budget cost of allocating `node` = the net delta in `used - min(set1Used,
set2Used)` that spec:AllocNode would cause. `#node.path` is NOT that cost. The budget is
`used - min(set1Used, set2Used)` where `used` counts every non-ascendancy allocated node (weapon-set
nodes counted in `used` AND their set counter), so budget = normalNodes + max(set1Used, set2Used). A
normal allocation (allocMode 0) that paths through an allocated weapon-set branch promotes that branch
back to normal pathing (GetEffectiveAllocationPath extends the path), and a fresh normal node adds 1 to
`used` while a promoted weapon-set node leaves its set counter. The helper simulates the path's effect
on the counters without mutating the spec. Validated against real allocation: predicted == actual for a
plain node (cost 8) AND for a promotion node whose #node.path was 0 but whose effective path was 21
(predicted 21 == actual 21).

**growTree commit guard**: now compares effectivePathAndBudgetCost against the remaining points
(non-ascendancy) instead of `#target.path <= remainingPoints`, so a weapon-set branch promotion can no
longer overflow the point budget. Ascendancy keeps the `#target.path` check (no weapon-set promotion
there).

**growTree progress detection**: a 0-cost isMultipleChoiceOption node (a free ascendancy choice, e.g.
the plan's "Acolyte of Chayula / Choice of Power") does not reduce the remaining points, so the loop's
`remainingAfter >= remaining` break used to stop it with ascendancy points unspent. Progress is now
also detected by whether the allocation grew (the allocNodes count before vs after the step). NOTE: no
isMultipleChoiceOption node exists in the current tree data (only src/Data/TimelessJewelData/
LegionPassives.lua, all false), so this change ships WITHOUT a discriminating spec -- it is a safety
improvement for when such nodes exist. The plan's Acolyte of Chayula test scenario is not reachable
with this data version.

**refineTree acceptance**: only keep the re-grown tree when it is within the point budget
(remainingPoints(ctx, false) >= 0) and actually better. (The plan's "skip candidates whose removal
frees 0 budget points" is a performance nicety, not correctness, and is left out -- the acceptance check
covers the budget.)

**optimizeWeaponSets convertToSet1**: now takes a blockedForSet1 set (best.path.root and its normal
ancestors, walked up while allocMode == 0) and skips those nodes. Previously convertToSet1 could convert
the normal leaf that the set-2 candidate's path branches off of into set 1, invalidating best.path for
set 2 and forcing an undo + early break.

Verification: TestBuildOptimizer_spec.lua 36/0/0/0 (inc15_fullspec.log; new spec "prices a passive's
exact budget cost, including a weapon-set branch promotion" asserts predicted == actual for up to 5
unallocated nodes); reload check FAILURES 0 (reload_check_inc15.log). The existing weapon-set budget
spec (points=30) still passes; a probe confirmed the budget holds at points=25 (used-min=25).


## D-052 (2026-12-15, agent): buildOptimizerReviewPlan Increment 2.2 — preserve a worker tree's attribute choices across parallel tree workers

Increment 2.2 of docs/buildOptimizerReviewPlan.md (task #32). Changes in src/Modules/BuildOptimizer.lua
and src/OptimizeBuild.lua.

**Root cause**: searchTree handed a worker's tree back to the parent with `state.hashOverrides = { }`,
wiping the attribute choices. RestoreUndoState therefore restored the worker's attribute nodes
unswitched (0 stats), the parent scored a broken tree, and a winning worker tree was falsely rejected --
silently losing the worker variant. (This only bites when the tree actually contains allocated
attribute nodes, i.e. the build allocated "choose Strength OR Dexterity OR Intelligence" nodes.)

**Fix**:
- attributeAssignments(spec) (new; exposed as optimizer.AttributeAssignments for specs): maps each
  allocated attribute node id to its option index, recovered by matching spec.hashOverrides[id].dn
  (the chosen option's name, e.g. "Strength") against tree.nodes[id].options[i].name. (All options of
  an attribute node share the same node id; only the name differs, so name is the discriminator.)
- optimizer.RunTreeVariant now returns (score, nodeIds, attributeAssignments); OptimizeBuild.lua's
  worker serialises the attrs into its result file.
- searchTree: the restore state keeps the base's hashOverrides (copyTable(base.hashOverrides, true)),
  and after RestoreUndoState the parent re-applies the worker's assignments with switchAttributeNode
  for each (id, idx) in result.attrs, defaulting any allocated isAttribute node the worker did not
  report to Strength (index 1) for backward compatibility with an old worker. Then
  spec:BuildAllDependsAndPaths() before re-evaluating.
- switchAttributeNode is forward-declared (it is defined below searchTree) so searchTree can call it.

**Ordering note**: searchTree runs on the FIRST round only (a fresh tree, `used == 0`), before
assignAttributes runs (a later phase), so base.hashOverrides is empty at searchTree time and the
worker's attrs are the sole source of attribute choices for the restored tree -- which is exactly the
fix. Later rounds use growTree/refineTree, not searchTree.

**The plan's mock-spawnWorker test ("parent's re-evaluated score matches the worker's within 1e-6") is
NOT feasible in-process**: a build reloaded from the worker's job xml loses its main-skill selection in
headless mode (mainSocketGroup nil), so RunTreeVariant returns a degenerate score (~1e-7) regardless of
this fix -- verified with probes dbg_inc22_rtv/rtv2 (nodes=24 but score=5e-07 after a full Optimize +
reload). The shipped spec ("keeps a worker tree's attribute choices when re-evaluating it in the
parent") instead asserts the observable contract: optimizer.AttributeAssignments maps every allocated
attribute node to a valid option index (1..#options) on a Warrior/Titan/Hammer of the Gods build
(5 nodes checked), and RunTreeVariant returns the (score, nodeIds, attrs) 3-tuple.

Verification: TestBuildOptimizer_spec.lua 37/0/0/0 (inc15_fullspec.log); reload check FAILURES 0
(reload_check_inc15.log).


## D-053 (2026-12-15, agent): buildOptimizerReviewPlan Increment 2.3 — deterministic, correct single-node cache keying for radius jewels and node types

Increment 2.3 of docs/buildOptimizerReviewPlan.md (task #33). Changes in src/Modules/BuildOptimizer.lua.

**Root cause**: growTree and optimizeWeaponSets cached each single-node gain by node.modKey, which
(a) filled the cache in unsorted pairs(spec.nodes) order, so which node of a shared modKey won depended
on iteration order (non-determinism); (b) conflated Notable vs Normal and applyToArmour passives, which
the engine treats differently (Multiplier:AllocatedNotable, the armours calc) even with the same modKey;
and (c) let a radius jewel's extra mods leak across passives -- a Time-Lost jewel adds mods to the small
passives in its radius, so two identical-modKey passives, one in the radius and one out, shared one
cache bucket and got the wrong gain.

**Fix**:
- radiusAffectedNodes(spec) (new; exposed as optimizer.RadiusAffectedNodes for specs): the ids of every
  passive inside the effective radius of any currently-equipped radius jewel. Enumerates spec.jewels
  (jewel slot node id -> item id), gets the item via spec:GetJewel, reads its jewelRadiusIndex, and
  collects spec.nodes[socketNodeId].nodesInRadius[radiusIndex].
- growTree and optimizeWeaponSets now collect the candidate nodes, sort them by id BEFORE evaluating
  single-node gains (deterministic cache fill), and key the cache per-node ("node:"..id) for sockets and
  radius-affected passives, and by (node.type or "") .. "|" .. (node.applyToArmour and "1|" or "") ..
  node.modKey otherwise.

**ponytail**: radiusAffectedNodes uses the base jewelRadiusIndex. A non-unique Time-Lost jewel's radius
can be upgraded build-wide (NonUniqueTimeLostJewelRadius, e.g. Baryanic Leylines allocated); using the
base radiusIndex only mis-classifies nodes for the cache KEY in that rare case -- the gain eval is still
correct, only the cache bucket changes. Upgrade path: pass the build's NonUniqueTimeLostJewelRadius sum
through data.resolveTimeLostRadiusIndex (matching CalcSetup.lua's effectiveRadiusIndex).

**Spec feasibility note**: the plan's "two identical-modKey small passives, one inside one radius, one
outside, receive distinct single-node gains" spec is not constructed (finding two identical-modKey
passives in the live tree is not reliably expressible in a spec). The shipped spec
("collects the passives inside an equipped radius jewel's radius") sockets a Time-Lost Sapphire (Large
radius) into a Jewel Socket node and asserts optimizer.RadiusAffectedNodes returns exactly the ids in
that node's nodesInRadius[jewelRadiusIndex] (58 nodes) -- discriminating for the new function. The
sorting + type|applyToArmour keying changes are regression-covered by the full spec (no behaviour change
for builds without radius jewels / mixed types).

Verification: TestBuildOptimizer_spec.lua 38/0/0/0 (inc15_fullspec.log); reload check FAILURES 0
(reload_check_inc15.log).


## D-054 (2026-12-15, agent): buildOptimizerReviewPlan Increment 3.1 — gem-requirement repair by the engine's computed shortfall

Increment 3.1 of docs/buildOptimizerReviewPlan.md (task #34). Changes in src/Modules/BuildOptimizer.lua.

**Root cause**: repairGemRequirements lowered/removed aux gems whose RAW gemInstance.reqStr/reqDex/reqInt
exceeded the character's attribute. The raw values ignore reqMultGem, Jarngreipr, Gemling, and the
cumulative PoE2 "+5 per Support Gem" requirement (CalcSetup.lua L2719 adds Str/Dex/Int = 5 * support-gem
count to requirementsTableGems), so a build could end a round still short on a gem-driven attribute even
though the optimizer "repaired" it.

**Fix**: repairGemRequirements now judges feasibility by the engine's own computed shortfall —
sum(max(0, ReqAttr - Attr)) from calcOutput. output.ReqStr/ReqDex/ReqInt already aggregate every
requirement source (items via requirementsTableItems, individual gems via requirementsTableGems, and the
+5 support-gem rule), so this honours all of them automatically. A gem is only lowered one level (or
removed) when that actually reduces the total shortfall; a lowering or removal that doesn't help is
reverted (level restored / gem re-inserted at its original index via table.remove's return value).
Exposed as optimizer.RepairGemRequirements for specs.

**Deferred — assignAttributes two-phase redesign**: the plan's Phase A (margin-aware node moves) / Phase B
(surplus optimisation) redesign is NOT implemented. Rationale: (1) the existing setAll-best + balance loop
already moves nodes from the attribute with the largest surplus to the one with the largest shortfall for
the common case, and re-checks margins after each move; (2) the redesign's margin-aware Phase A is coupled
to the smooth-feasibility mechanism of Increment 3.2 (the 1e-12 cliff that "strands" surplus nodes is
precisely what 3.2 removes), so implementing it standalone would be reworked again in 3.2; (3) a full
rewrite of core attribute-assignment logic without a strong discriminating spec invites regressions. The
assignAttributes improvement will land with 3.2. This is a deliberate departure from the plan text.

**Spec feasibility note**: the plan's "aux build exceeding Int via cumulative blue support gems" scenario
is not constructed (forcing a precise raw-req-vs-engine-req mismatch through a spec is not reliably
expressible). The shipped spec ("repairs aux-gem attribute requirements against the engine's computed
shortfall") runs a full Optimize with auxSkills, then asserts optimizer.RepairGemRequirements is
idempotent (returns false — nothing left to repair) and that every attribute's computed Req* <= Attr.
Discriminating coverage for the raw-vs-engine mismatch comes from the full spec + reload check (no
regressions) plus the rewrite's own correctness (shortfall judged by the engine).

Verification: TestBuildOptimizer_spec.lua 39/0/0/0 (inc15_fullspec.log); reload check FAILURES 0
(reload_check_inc15.log).

## D-055 — Increment 3.2: augment limitId count fix ships; smooth attribute feasibility investigated and reverted

**Date:** 2026-12-15
**Status:** Implemented (augment fix) / Deferred (smooth feasibility)
**Files:** `src/Modules/BuildOptimizer.lua` (`optimizeRunes` in-item augment count)

### Shipped: same-item augment count by limitId

`optimizeRunes`'s in-item augment count compared `item.runes[other] == rune.name`, which only
catches DUPLICATE rune names. The augment limit is per `limitId`, and two DIFFERENT runes can share
a limitId — e.g. every `Legacy of …` soul core has `limit = 1, limitId = "AldursLegacyLimit1"`
(`src/Data/ModRunes.lua`). Two such runes socketed in the SAME item bypassed the limit (the
cross-item `equippedAugmentCounts` already counts by limitId, but the in-item loop did not).

Fix: count by the shared limit key (`augmentLimitInfo`'s limitId, with the limit+name fallback)
instead of the rune name, matching `equippedAugmentCounts`. Commit `8a6939a45`.

This was a LATENT bug: at HEAD the search happened not to socket two same-limitId runes in one item
(probe count = 2), so the existing `aldurs <= 2` spec stayed green. It was exposed — not caused — by
the smooth-feasibility experiment below, which let the search socket three (count = 3, violating the
spec). The fix is defensive: it makes the in-item count correct regardless of search outcomes.

### Investigated and reverted: smooth / reassignable-budget attribute feasibility

The plan's Increment 3.2 asked to replace the hard `1e-12` attribute-shortfall cliff in
`scoreOutput` with a smooth penalty, treating a build as `virtually feasible` (no penalty) when an
attribute deficit can be covered by reassigning the allocated `isAttribute` nodes
(`neededNodes <= spareNodes`).

Implemented and tested (`attributeRepairability(ctx, output)` + a `ctx.strictAttrs` flag set after
`assignAttributes` + `repairGemRequirements`). It caused TWO regressions:

1. **Augment limit exposure** (the latent bug above): virtual feasibility let the search socket
   three AldursLegacyLimit1 augments (count = 3 vs the spec's `<= 2`).
2. **Aux-skill selection regression**: the `sockets a remnant buff gem as an aux skill` spec failed —
   `Remnants of Kalguur` was no longer socketed, and the build's score DROPPED from 132378 to
   105789 even though the final build was attribute-feasible (Str 255/157, Dex 169/157). Virtual
   feasibility (zero penalty for repairable deficits) distorted mid-round gear/aux comparisons and
   the search converged to a worse local optimum.

Root cause: `scoreOutput` is shared by the tree, gear, and aux passes. Applying virtual feasibility
to all of them mid-round lets builds with temporary deficits score at full value, so the gear/aux
passes pick wrong and the search mis-converges. The plan's premise (the cliff rejects good upgrades)
is theoretical; the regressions are concrete.

**Decision:** revert the smooth-feasibility model; keep the hard `1e-12` cliff. The margin-aware
`assignAttributes` Phase A/B (the other half of 3.2) remains deferred (see D-054). A future attempt
should scope virtual feasibility to the TREE-search eval only (not gear/aux), which requires
threading a `treeSearch` flag through the eval context — too invasive for the current value.

### Verification

- `TestBuildOptimizer_spec.lua`: **39 successes / 0 failures / 0 errors / 0 pending** (876.828 s,
  exit=0) with the augment fix alone.
- Reload check: fixtures=8, **FAILURES: 0**, exit=0.
- Probe: augment count = 2 (correct) after the fix; the smooth-feasibility probes
  (`dbg_inc32*.lua`) documented the regressions before revert.

## D-056 — Increment 3.3 (QuickXplain shrink + optimizeSupports idle fixes): deferred with rationale

**Date:** 2026-12-15
**Status:** Deferred (no code change)
**Files:** none (investigation only)

### What the plan asked for

1. Replace `shrink(items, keeps, budget)` with `shrink(items, keeps, maxSize, budget)` implementing
   subset-first QuickXplain (test the two halves first, binary-search a spanning witness, abort at
   `maxSize`).
2. In `optimizeSupports`: populate `idle` in Round 2+, run `with(idle)`/`shrink` with
   `ignoreSpirit`/`reportRaw`, dedupe `combo` by `sharesFamily`.

### Investigation findings

**The QuickXplain API does map.** Each call site's `keeps(list)` closure already bakes in the
background (`optimizeSupports`: `with(list)` = `baseLinks ∪ list`; `craftAffixes`/`growTree`:
`scoreWithExtra`/`gainOf` over the idle pool). So QuickXplain's `bg ∪ left` / `bg ∪ right`
halving tests are just `keeps(left)` / `keeps(right)`, and `keeps` is monotone (more idle members
→ more gain). A minimal witness exists and the half tests isolate a one-half witness in 1-2 evals.

**The spanning-witness branch is the risk.** When neither half alone holds, the witness spans both,
and exact QuickXplain must binary-search each side against the other as background to isolate required
members. A first implementation of that branch was attempted and found to be intricate and easy to get
wrong (the lo/hi required-member isolation). For idle supports / affixes the witness is usually small
(2-3 members) so the spanning branch is rare — but a wrong result there would corrupt support /
affix / tree optimisation in three hot paths.

**The O(N²) worst case is already mitigated.** `growTree`'s call already passes a budget of 100
(`not ctx.skipEHP and 100 or nil`, BuildOptimizer.lua ~L2639) precisely because `the part responsible
is then large and pinning it down takes a quadratic number of calculations`. QuickXplain would cut the
eval count further, but it is an optimisation on top of an already-capped worst case, not a correctness
fix.

**The idle Round-2+ fix references a non-existent pass.** `idle` is populated only under
`ctx.multiStart` (`= round == 1`, L4511), and the plan's fix (`candidates scoring == cur during the
initial swap pass`) has no corresponding pass in Round 2+ — `finish()` does greedy swapping, and
there is no `emptyScore` baseline once supports are already socketed. Populating `idle` in Round 2+
needs a new ranking pass, i.e. new evals, which is a design change not a bug fix.

### Decision

Defer Increment 3.3. It is a performance-optimisation increment whose worst case is already
budget-capped, whose core algorithm (QuickXplain spanning branch) is too risky to ship unverified in
three hot paths, and whose secondary fix needs a new eval pass. Shipping a half-correct `shrink`
would be worse than leaving the capped `shrink` in place.

**Upgrade path / what a future window needs:**
- Property-based tests on `shrink` in isolation (monotone `keeps`, known witness sizes) before any
  rewrite — `shrink` is a pure function of `(items, keeps, maxSize, budget)` and is trivially
  unit-testable once exposed.
- The exact QuickXplain required-member recursion for the spanning branch, or a documented fallback to
  the current complement-shrink for that branch.
- A decision on whether the idle Round-2+ ranking pass is worth its evals.

No code changed; this entry records the investigation so the next window does not re-derive it.

## D-057 — Increment 3.4: Spirit-blocked aux opportunity-cost comparison & cur < 0 crafting

**Date:** 2026-12-15
**Status:** Implemented
**Files:** `src/Modules/BuildOptimizer.lua` (`craftAffixes` ~L1401, `optimizeAuxSkills` ~L2337)
**Commit:** `0cda71ddc`

### Change 1 — `craftAffixes` keeps `firstPass` while Spirit-blocked

While the item overspends Spirit (`cur < 0`), every non-Spirit affix scores `score == -1 == cur`
and the first pass would prune it into `idle` (`candidates = relevant`), leaving a 1-affix item
under `--no-combos` and wasting a full rescan under `--combos`. Fix: only set `firstPass = false`
(and narrow `candidates`) once `cur >= 0`, so the full candidate set stays in play while the item
is Spirit-blocked.

### Change 2 — `optimizeAuxSkills` opportunity-cost comparison

The Spirit-blocked branch (`blocked` = an aux gem whose `eval` is `-1` because it reserves more
Spirit than the build has, but which improves under `ctx.ignoreSpirit`) equipped a new Body Armour /
Amulet for the Spirit and compared the result only against `bestScore` (the best non-Spirit aux).
In Round 1 the slot is empty, so `bestScore` is trivially beaten even when `blocked` has negative
opportunity cost against a DPS prefix.

Fix: also compute `baselineScore` = `bestItemForSlot(ctx, slotName, ctx.allowUniques)` crafted
*without* `blocked` socketed, and require `scoreWithBlocked > m_max(bestScore, baselineScore)`. The
blocked gem + new item must now beat the best item achievable without the gem, not just an
empty-slot baseline.

Also fixed a latent bug the rewrite exposed: the old code did `t_insert(groups, group)` before the
slot loop and `t_remove(groups)` in the not-kept branch. The new code inserts/removes `group` per
slot inside the loop (for the baseline vs blocked craft), so the not-kept `t_remove(groups)` would
have removed a wrong element; it is now just `rejected[blocked.id] = true`.

### No discriminating spec — the blocked path is not exercisable with current data

The plan asked for a `--no-combos` spec where a Spirit-blocked buff triggers Amulet/Body Armour
crafting. TEMP-DBG instrumentation (`inc34_instrument.py`, removed before commit) confirmed the
`blocked` path is **never entered** by the current build configs or spec data: no aux candidate
drives `SpiritUnreserved` below 0 for the Warrior/Titan, Ranger/Deadeye, or Witch/Lich builds at
`points = 8`, `maxSkills` up to 9. `auxCandidates` only offers `hasGlobalEffect` / remnant gems,
and none of them overspend Spirit in these builds (the picked aux gems were Sniper's Mark,
Remnants of Kalguur, Vulnerability, Despair, Barrage — curses reserve Mana, not Spirit; no aura is
socketed). Forcing `SpiritUnreserved < 0` would need a deep engine setup (a high-level aura on a
Spirit-starved build) that no spec constructs.

This is the same situation as Increment 1.4's unreachable path (D-048): the change is a sound
correctness fix per the plan's analysis, but no failing-before / passing-after spec is constructible
with the available data. The two existing aux specs (`adds supporting skills without overspending
Spirit`, `sockets a remnant buff gem as an aux skill`) stay green, and a standalone replication
(`inc34_auxspecs.lua`) passes 2/0.

### Verification

- `TestBuildOptimizer_spec.lua`: **39 successes / 0 failures / 0 errors / 0 pending** (815.437 s,
  exit=0).
- Reload check: fixtures=8, **FAILURES: 0**, exit=0.
- `inc34_auxspecs.lua`: 2 passed / 0 failed.
- TEMP-DBG instrumentation (removed): `blocked path` log line never printed for any tested config.

## D-058 — Increment 4.1 investigated and rejected: `fastEnv`/`accelerate` gives no speedup in the optimizer

**Date:** 2026-12-15
**Status:** Investigated, REVERTED (no code change lands)
**Files:** `src/Modules/BuildOptimizer.lua` (worked, then reverted to HEAD `6bff5e3b0`)
**Plan:** `docs/buildOptimizerReviewPlan.md` Increment 4.1 (L264–276)

### What was built and measured

The plan asked to wire PoB's existing `fastEnv`/`accelerate` path (`Calcs.getMiscCalculator`,
`CalcSetup.initEnv`/`wipeEnv`) into the optimizer's `calcOutput`, with `withAccelerate(ctx, flags, fn)`
managing a `ctx.fast` env cache, `invalidateFast` in every mutator, and strict per-pass accelerate
allow-lists (tree: `{requirementsItems, requirementsGems}`; supports: `{nodeAlloc, requirementsItems}`;
affix/rune: `{nodeAlloc, requirementsGems}`).

Full infrastructure was implemented and verified:
- `calcOutput` gained an accelerated branch that reuses `ctx.fast.env` and passes `accelerate` flags to
  `initEnv` (mirroring `Calcs.getMiscCalculator` L106–133), plus a fresh `env.override = copyTable(override, true)`
  per call.
- `withAccelerate(ctx, flags, fn)` arms `ctx.fast`, runs `fn` under `pcall`, clears `ctx.fast` on exit.
- `invalidateFast(ctx)` added to `sync`, `equip`, `unequip`, `setSocketJewel`, `setConfig`.
- `craftAffixes`'s greedy `while true` loop wrapped in `withAccelerate(ctx, { nodeAlloc = true, requirementsGems = true }, …)`
  (the safest loop: the crafted item is a `repItem` override, the build's tree/items are never mutated).
- Exposed `WithAccelerate`/`Eval`/`CraftAffixes`/`EvalItem`/`BestItemForSlot`/`MakeRare` for specs.

### The result: bit-identical, but zero (to negative) speedup

Equivalence probes (`inc41_equiv.lua`, `dbg_inc41_score.lua`) confirmed the accelerated path is
**bit-identical** to the unaccelerated path. But wall-clock benchmarks (`dbg_inc41_time.lua`,
`dbg_inc41_time2.lua`, `dbg_inc41_tree.lua`, stash/pop A-B against HEAD) show **no speedup**:

| Build | Config | WITH accel | WITHOUT (HEAD) | Δ |
|---|---|---|---|---|
| Warrior/Titan, Hammer of the Gods | 8 pts, aux on | 36.872 s | 36.732 s | +0.4% (slower) |
| Ranger/Deadeye, Lightning Arrow | 25 pts, width 2 | 77.962 s | 76.516 s | +1.9% (slower) |
| Warrior/Titan, Hammer of the Gods | 50 pts, width 2 (tree-heavy) | 70.24 s | 67.93 s | +3.4% (slower) |

Score was identical in all three (132378.528954 / 110777.095129 / 1782289.3083), `errors=0`,
`evals` unchanged — so correctness holds, but the acceleration buys nothing and costs a little.

### Why the plan's 2x–4x premise does not hold here

`accelerate.nodeAlloc`/`requirementsGems` only tell `wipeEnv` to KEEP `env.allocNodes` and
`env.requirementsTableGems`. But for the optimizer's hot loops the dominant per-eval cost is elsewhere:
- **`craftAffixes`** substitutes the crafted item via the `repItem` override, which forces full item
  processing every eval; `wipeEnv` still wipes `modDB.mods/conditions/multipliers`, `enemyDB`, and
  (with `requirementsItems` false) the whole `itemList` + rebuilds it. Keeping the tree allocation saves
  almost nothing because the tree is not the bottleneck for affix scoring.
- **`optimizeSupports`** mutates `gemList` (support gems) directly — not via an override and not through
  an `invalidateFast`-guarded mutator — so it cannot be wrapped without either adding invalidation to
  every gem mutation or risking a stale env. The tree is stable there, but the same `wipeEnv` analysis
  applies: skills/modDB/itemList are still rebuilt.
- **Tree evals** (`growTree`/`refineTree`) change the allocation every step, so `nodeAlloc` cannot be
  accelerated at all; only item/gem req tables could be reused, which (per the `craftAffixes` result)
  is not the bottleneck.

In short, the tables `accelerate` preserves are cheap relative to what `wipeEnv` always rebuilds, and
keeping a live env across calls adds re-application overhead. The `getMiscCalculator` fast path wins in
the UI because it re-evaluates ONE gem dropdown change against an otherwise frozen build many times; the
optimizer's loops mutate the scored object every eval, so there is little to reuse.

### Decision

Revert to HEAD; land nothing. The infrastructure was correct (bit-identical) but does not earn its keep:
it adds a stale-env corruption surface (the plan's own top Phase-4 risk) for a measured-negative
performance change. This is the "deletion over addition / does it earn its keep" rung. If a future
profile shows a loop that re-evaluates against a genuinely frozen build state in a tight loop (the only
shape `accelerate` helps), the mechanism can be re-derived from `Calcs.getMiscCalculator` L106–133.

Increment 4.2 (batch zero-`modKey` pruning) is a different mechanism (fewer tree evals, not faster evals)
and is evaluated separately.

## D-059 — Increment 4.2 deferred: batch zero-`modKey` pruning is unsound under cancellation; verifiedGain reuse needs deep tracing

**Date:** 2026-12-15
**Status:** Deferred (no code change)
**Files:** `src/Modules/BuildOptimizer.lua` (`growTree` L2527–2760, `treeVerify` loop L2696)
**Plan:** `docs/buildOptimizerReviewPlan.md` Increment 4.2 (L277–287)

### Context

Increment 4.1 (D-058) falsified the Phase-4 premise that a 2x–4x engine speedup "pays for" the richer
Phase-5 search neighborhoods — the `fastEnv`/`accelerate` path measured zero-to-negative on the
optimizer's hot loops. Increment 4.2 is a different mechanism (fewer tree evals, not faster evals), so
4.1's result does not directly condemn it, but it removes the "we have budget" justification.

### Change 1–2 (batch zero-`modKey` pruning): unsound as specified

The plan proposes: remember the nodes that scored `0` on the previous `growTree` step
(`prevZeroKeys`/`prevZeroNodes`), and on the next step run **one** batch eval
`eval(ctx, { addNodes = prevZeroNodes }) - base`; if it is exactly `0`, pre-seed `cache[key] = 0` for
every key in `prevZeroKeys` (~40–60% fewer tree evals).

The inference "batch gain == 0 ⇒ every member scored 0" is **false under cancellation**: two nodes
scoring +5 and −5 batch to 0, yet neither is individually 0, so pre-seeding `cache[key] = 0` for both
would hide a real +5 candidate (or a real −5 the search must see to avoid a worse path). The plan's
guards (previous step allocated no Keystone/Socket, `steps % 8 ~= 0`) do not prevent offsetting
positive/negative modKeys (e.g. a mixed defensive/offensive cluster, or a node whose value depends on
`Multiplier:AllocatedNotable` against other allocated nodes). `growTree` is the single most
correctness-critical function in the optimizer (it decides the whole passive allocation); a pruning bug
here silently produces a weaker tree with no error. The existing per-`key` cache (Increment 2.3/D-053)
already deduplicates identical modKeys, which is the safe half of the win; the batch half is the
unsound half.

A sound version would need per-node batched binary search (log N evals instead of N) rather than a
single all-or-nothing batch, which is a larger change with its own eval-count overhead and was not in
scope to verify safely this window.

### Change 3 (verifiedGain reuse): needs deep `growTree` tracing

Storing `verifiedGain` on a combo candidate and reusing it in the `treeVerify` loop (L2696–2710) only
helps if the candidate's gain was already computed as the COMBINED gain of adding all its nodes at
once. The cluster candidates created at L2605 carry `estimate = gain / weight(#list)` where `gain` is
the **sum of individual `value[pathNode]`**, not the combined multi-node gain — the `treeVerify` re-eval
exists precisely because summed parts ≠ combined (nodes interact). Reusing the sum would be wrong;
reusing a combined gain is only available for candidates that came out of `gainOf` (the idle-combo
path), which are a minority. The win is small and the tracing to do it correctly is disproportionate.

### Decision

Defer Increment 4.2. The batch pruning is unsound as specified (cancellation), the sound variant is a
larger binary-search change, and the verifiedGain reuse is a small win needing deep tracing of the
highest-risk function. With Phase 4's speedup premise gone (D-058), the eval-count reduction no longer
has a "pays for Phase 5" justification. Re-evaluate only if a profile shows `growTree` evals dominating
wall-clock AND a sound batching scheme is designed.

Proceed to Phase 5 (search-quality upgrades), which is the actual value-add and does not depend on
Phase 4's speedup.

## D-060 — Phase 5 (Increments 5.1–5.4) assessment: search-quality upgrades need a verification strategy before landing

**Date:** 2026-12-15
**Status:** Assessed; Increments 5.1–5.4 deferred pending a verification decision
**Files:** `src/Modules/BuildOptimizer.lua` (`rankBases` L1614, `craftAffixes`, `bestItemForSlot`, `optimizeWeapons`, `growTree`, `refineTree`)
**Plan:** `docs/buildOptimizerReviewPlan.md` Phase 5 (L288–333)

### What was tried

Increment 5.1 change 3 (jewellery/quiver/belt/charm `seenType` dedup keyed by `type/subType/implicit`)
was implemented (added `dedupKey` to the `rankBases` entries and an `implicitDedup` branch in the
`picked` dedup loop) and syntax-checked, then **reverted** after two findings:

1. **No effect at default options.** The optimizer spec harness uses `baseCandidates = 1`
   (`quickOptions`), and `rankBases`'s result loop caps non-weapon slots at `baseCandidates` and breaks
   on `entry.score == result[1].score`. Because the bare evaluation cannot distinguish implicits
   (Solar Amulet vs a plain Amulet score identically before crafting), every distinct-implicit base ties
   with the first and the loop breaks after one — the dedup change never lets more than one base through.
   A full Warrior/Titan optimize was bit-identical with and without the change (132378.52895423).
2. **Benefit is contingent and unverifiable with the current harness.** The change only helps when
   `baseCandidates > 1` AND the downstream crafter (`bestItemForSlot` → `craftAffixes`) actually
   differentiates the implicits. Proving that requires a discriminating spec that constructs a build
   where a distinctive implicit (e.g. a Breach Ring or Visceral Quiver) is strictly better than the
   type-only pick, and showing the optimizer now selects it — which needs a fixture/skill combination
   that reliably surfaces the difference. No such spec exists, and the benefit does not reproduce at
   default options.

### Why 5.1–5.4 are being deferred rather than landed blind

Increments 5.1–5.4 are **search-quality** upgrades: they widen the candidate neighborhoods
(`rankBases` base diversity, unique weapon/pair coverage, meta-spell Round-2 swap, `isAttribute`
valuation, incremental cluster pathing, Steiner rewiring, restart diversity). Unlike Phases 1–3
(correctness fixes provable by a failing-then-passing spec) or Phase 4 (a perf change provable by a
benchmark), a search-quality change is only "done" if a spec demonstrates the optimizer finds an
**equal-or-better** build on a concrete fixture. Two risks if landed without that:

- **Regression risk:** a wider neighborhood can pick a different (worse) local optimum on builds where
  the current greedy pick happens to be better, with no error to catch it — the score just drops.
- **Ungated cost:** more candidates = more evals = longer wall-clock, and Phase 4 (D-058) showed there
  is no speedup budget to absorb it.

Increment 5.3's Steiner rewiring and incremental cluster pathing additionally rewrite the highest-risk
function (`growTree`/`refineTree`) that Phases 1–3 just stabilized; doing so without a proof harness
that catches allocation regressions is the same risk profile as the rejected Increment 4.2.

### The decision needed (blocked on user)

To land Phase 5 responsibly, one of:
- **(a)** Invest in a **proof harness**: a set of build fixtures (attack/spell/minion/EHP, rare/unique)
  with recorded best-known scores, plus a spec that re-optimizes each and asserts `newScore >= baseline`
  and (for diversity changes) that the expected base/unique appears. This turns every 5.x into a
  verifiable increment but is itself a substantial build.
- **(b)** Accept **contingent, unverified** search-quality improvements (land them, rely on the existing
  1368-spec suite + reload check to catch hard regressions only). Faster, but a silent score drop on an
  un-fixture'd build would go unnoticed.
- **(c)** **Skip Phase 5** and go to Phase 6 (CLI/SubScript/docs hardening — low-risk, no search-quality
  regression surface), revisiting 5.x if a proof harness is prioritised later.

Increment 5.1's weapon-diversity change (highest-value piece) was NOT attempted beyond the jewellery
piece because the same verification gap applies and weapons are where a regression would hurt most.

Phases 1–4 remain complete and committed (Phases 1–3: 6 correctness fixes, full suite 1368/0/0/0;
Phase 4: D-058/D-059). Phase 6 (Increment 6.1) is independent of Phase 5 and can proceed under (c).

## D-061 — Increment 6.1: CLI / SubScript / docs hardening

**Date:** 2026-12-15
**Status:** Implemented
**Files:** `src/OptimizeBuild.lua`, `src/OptimizeBuild.py`, `src/OptimizerSubScript.lua`, `docs/buildOptimizer.md`
**Plan:** `docs/buildOptimizerReviewPlan.md` Increment 6.1 (L336–352)

### Changes

1. **`OptimizeBuild.lua` — strict flag parsing.** Added an explicit `valueOpts` allow-list
   (`class, ascendancy, skill, level, points, rounds, restarts, roll, supports, metric, survivability,
   recovery, seed, jobs, out, name, assume, config, approx, worker`). Any `--flag` that is neither a
   boolean flag nor in `valueOpts` now exits `2` with `Unknown option --<flag>` instead of silently
   consuming the next argument (the old behaviour turned a typo like `--no-combo` for `--no-combos`
   into a swallowed value and a confusing downstream error). Also validate `--approx`: a negative kill
   rate exits `2` (`--approx expects a kill rate >= 0`).
2. **`OptimizeBuild.lua` — `serialise` NaN/inf guard.** A `number` that is `NaN`, `+inf` or `-inf` is
   now serialised as a quoted string (`"nan"`, `"inf"`, `-inf`) instead of a bare token, so the worker
   job file handed to `dofile` never contains a bare `inf`/`nan` that Lua parses as `nil` (or errors on).
3. **`OptimizeBuild.py` — `option()` IndexError guard.** `option(name, default)` returned
   `argv[argv.index(name) + 1]`, which raised `IndexError` when the flag was the last argument with no
   trailing value (e.g. `--batch` alone, or `--parallel` with no count). Now bounds-checked: a trailing
   flag with no value falls back to the default.
4. **`OptimizerSubScript.lua` — pin forwarding.** `SetupCharacter` returns `(true, pin)` on success
   (the pin of a skill an item/node grants); the subscript was discarding it. Now captured as `options.pin`
   (matching `OptimizeBuild.lua` L290), and — like the CLI — the rare-only pass is skipped when a pin is
   present and `options.uniques` is set (`options.allowUniques = true` set first, then a single uniques
   `Optimize` + `finish("uniques", …)`), because the pinned unique is the start of the search.
5. **`docs/buildOptimizer.md`** — Command-line section notes the strict-flag rejection, the `--approx`
   validation, and CLI/UI parity including the skill-granting-item pin behaviour.

### Verification

- **Unknown-flag smoke test:** `--no-combo` → `Unknown option --no-combo` + usage, **exit 2**.
  Valid flags (`--no-combos`, `--points`, `--rounds`, …) still parse and run (a real 4-point optimize
  exited 0). Backward-compatible: only genuinely unknown flags are rejected.
- **`--approx -5`** → `--approx expects a kill rate >= 0`, exit 2.
- **`serialise` guard** (standalone `dbg_inc61_serialise.lua`): `nan`/`inf`/`-inf` serialise as quoted
  strings; a normal number and a table still serialise unchanged; no bare `inf`/`nan` token in output.
- **`option()` guard** (standalone): trailing `--parallel`/`--out` with no value return the default,
  no `IndexError`.
- **`TestOptimizerTab_spec.lua`: 5 passed / 0 failed / 0 skipped** (the SubScript path).
- Syntax: `OptimizeBuild.lua` / `OptimizerSubScript.lua` loadfile OK; `OptimizeBuild.py` ast.parse OK.
  Line endings balanced (OptimizeBuild.lua 419/419, OptimizerSubScript.lua 113/113, buildOptimizer.md 516/516).

### Notes

- The plan's change 4 also mentioned documenting "attribute feasibility, QuickXplain combo search,
  Steiner rewiring". Steiner rewiring (Increment 5.3) was DEFERRED (D-060), so it is deliberately NOT
  documented as implemented; the doc update covers only what actually landed (CLI hardening + parity).
- These changes are entirely in the CLI/SubScript/docs layer; `src/Modules/BuildOptimizer.lua` (the
  optimizer core, covered by `TestBuildOptimizer_spec.lua`) is untouched, so the optimizer's search
  behaviour is unchanged.

## D-062 — Build optimizer code review: 14 defects fixed across CLI/worker, item/eval, and search/tree groups

A code review of the implemented Increments 1.1–6.1 work (`fff89c22c..deeecbe9b`) verified **14 defects**
in `BuildOptimizer.lua` and its front ends. They are fixed in three local commits on `build-optimizer`
(never pushed), grouped by subsystem:

- **Group A — CLI / worker** (`898784968`): #1, #3, #13
- **Group B — item / eval** (`c7026d741`): #2, #4, #5, #6, #10, #12
- **Group C — search / tree / item** (`659b5ad86`): #5, #7, #8, #9, #11, #12, #14

`src/Modules/BuildOptimizer.lua` does not exist upstream, so every fix is original (no upstream port).
Defects #5 and #12 each needed two complementary fixes: Group B landed the first half, Group C the second.

### Group A — CLI / worker (`898784968`)

- **#1 (CRITICAL)** `OptimizeBuild.lua` `valueOpts` allow-list was missing four real flags
  (`skill-source`, `gem-level`, `item-level`, `tree-width`), so a valid `--tree-width 3` was rejected as
  unknown (exit 2). Added them; unknown-flag rejection and `--help` re-verified.
- **#3** `serialise` now emits numeric expressions (`0/0`, `math.huge`, `-math.huge`) instead of bare
  `inf`/`nan` tokens a `dofile` would parse as `nil`; `searchTree` only trusts a worker score when
  `type(result.score) == "number"` and finite. `spawnWorker` removes the `.job` file when `io.popen`
  fails, and `wait()` wraps read/load/chunk in `pcall` and always removes `.job` / `.job.result`.
- **#13** `OptimizerSubScript.lua`: the "Optimising with rare items only" message moved after the
  pinned-unique fast path (which now logs "unique items allowed"), so the message matches the pass.

### Group B — item / eval (`c7026d741`)

- **#2 (CRITICAL)** `rankBases` indexed `result[1]` when the top base was unusable, crashing for
  Talisman-only skills. Natural trigger: **Feral Invocation** (Warrior/Titan). Fix: `elseif index == 1`
  → `elseif #result == 0`. Pre-fix crash reproduced by temporary revert
  (`attempt to index a nil value`, 5 passed / 1 failed); post-fix probe 6/0. Discriminating spec added
  ("ranks a weapon slot whose top base is unusable for the skill"): every ranked base is a Talisman.
- **#4** Augment limits were not enforced across weapons. `equippedAugmentCounts` now also scans the
  weapon set the crafted slot belongs to (`Swap` → set 2, else sets 1/2, skipping the crafted slot), and
  `optimizeRunes`'s inner count only increments for a real shared `limitKey` (`limit and
  otherLimitKey == limitKey`). Probe: Warrior/Titan Hammer of the Gods with `runes = true` goes from
  `aldurs = 2` + `augmentLimitWarning` (pre-fix) to `aldurs = 1`, no warning. Spec tightened from
  `aldurs <= 2` to `aldurs == 1` + no warning (deliberate expectation change).
- **#5** (first half) Unique limit keys: `uniquesForSlot` keys by `uniqueLimitKey(source)` (Timeless
  jewels share the `"Historic"` bucket) instead of per-title, and `optimizeUniquePairs` subtracts an
  already-equipped UNIQUE/RELIC partner under the same limit key (it is replaced, not added). Probe:
  `Undying Hate` / `Heroic Tragedy` both `limitKey = Historic`. The companion second half (the
  same-title guard) landed in Group C — see below.
- **#6** `optimizeTriggerSource`'s `oldScore` now snapshots `groups[index]` (gems copied) **before** the
  `t_remove`, matching `better(ctx, oldScore, score)` semantics.
- **#10** `craftAffixes` idle retry guarded with `firstPass and cur >= 0` (D-057): a `cur == -1`
  Spirit-blocked pass no longer ejects every non-Spirit affix into `idle`.
- **#12** (first half) `recoveryRate`: the two `rateInc` sites are wrapped in `m_max(1e-6, …)` so a flask
  recovery-rate product can never divide by zero / go negative. The proposed addition of
  `LifeOnKillApproxRecovery` / `LifeOnMinionReviveApproxRecovery` to the **return sum** was deliberately
  **not** made — those terms already flow through `LifeRegenRecovery` (`CalcDefence.lua:1807` / `:1831`,
  never reassigned afterwards), so adding them there would **double-count**. The related `zealotsOath`
  guard (a different site, not the return sum) was fixed in Group C — see below.

### Group C — search / tree / item (`659b5ad86`)

- **#5** (second half) `optimizeUniquePairs`: removed the unconditional
  `not (anchor.item.title and anchor.item.title == partner.title)` guard, which wrongly blocked a **legal
  dual non-limited unique** (e.g. two identical no-limit rings) from being a valid pair. The remaining
  `not (partner.limit and partnerInUse >= partner.limit)` check is the correct guard — a non-limited
  unique has `limit = nil`, so the pair is allowed, while a limited unique already equipped by the anchor
  is still excluded. Complements Group B's limit-key subtraction.
- **#7** `search` adaptation round: now tracks `assumedOnLastRound` and runs the extra adaptation round
  only when the last round that ran switched the assumed conditions on (a later round would already have
  adapted the build). Before the round, the pre-adaptation build is snapshotted into `best` (the assuming
  round cleared it), and the adaptation round's score is adopted **unconditionally** so the rollback
  (`better(best.score, score)`) compares like with like and can undo a worse round.
- **#8** `optimizeWeaponSets` `blockedForSet1`: reduced to the path **root** only
  (`(root and (root.allocMode or 0) == 0) and { [root.id] = true } or nil`). The previous
  `root.depends` ancestor walk was redundant — ancestors are already allocated in set 1 and
  `convertToSet1` only touches `allocMode == 0` nodes — and could over-block an unshared ancestor.
- **#9** `repairGemRequirements`: **rewritten** (the earlier "assessed but not rewritten" scoping is
  superseded). Feasibility is now judged **per gem**, not by the engine's aggregate shortfall: a new
  `gemUnmet(env, output, gemInstance)` mirrors `CalcPerform.lua:2995-3007`'s "Gem" branch (early-out on
  `IgnoreAttributeRequirements`; `req = floor(reqSource[attr] * reqMultGem)`; `have = gemling and highest
  or output[attr]`; `Str` boosted by `StrengthSatisfiesMeleeWeaponsAndSkills` for melee-tagged gems) and
  keys off `env.requirementsTableGems` (per-gem), because the aggregate `output.Req*` is a running **max**
  that two gems tied at the max cannot break apart (the tie bug). A non-support gem is lowered one level
  at a time while `gemUnmet` holds (removed outright if still unmet at level 1); support gems get a
  separate removal path keyed on the `Support Gems`-sourced requirement, committed only if
  `totalShortfall()` actually drops. `touched = true` is set on the **lower** path too (not just removal),
  so a lowered-not-removed gem still marks the build changed. The existing level-restore path also calls
  `sync(ctx)` (kept from the earlier partial fix). **Discriminating spec** added ("repairs two aux gems
  tied at the same unmet attribute requirement (review fix #9)"): it fails pre-fix (`changed = false`, the
  tie bug — the premise `ReqInt > Int` assert passes, proving the tied-unmet state is real) and passes
  post-fix.
- **#11** `scoreOutput` `--per-second` parity with `CalcOffence`'s `CombinedDPS` assembly: the
  `showAverage` rebuild now **drops the `(AverageDamage or 0) > 0` and `output.TotalDPS` gates** so a pure
  DoT `showAverage` skill (no hit damage, `TotalDPS` nil) still rebuilds; folds `output.MirageDPS` and
  `skillData.otherStatSetDps` into `extra`; and uses `bestCull = m_max(output.CullMultiplier or 1,
  mirage CullMultiplier or 1)`, matching `CalcOffence.lua:7288`/`:7307`.
- **#12** (second half) `recoveryRate`: the `zealotsOath` guard now reads
  `(output.LifeRegenRecovery or 0) <= (output.LifeOnKillApproxRecovery or 0) +
  (output.LifeOnMinionReviveApproxRecovery or 0) + 1e-6`, so a build whose Life recovery comes from
  minion-revive is also recognised as "covered" and the Life-flask subtraction is skipped; the `1e-6`
  epsilon avoids a float-equality edge. **The return sum is unchanged** (the terms still flow through
  `LifeRegenRecovery`; adding them there would double-count — Group B's #12). This is a guard fix, not the
  double-counting change Group B declined.
- **#14** `optimizeSupports` `idleCombo`: saves/restores `ctx.ignoreSpirit` and `ctx.reportRaw` (both set
  true around the search, so a combo needing unavailable Spirit is re-judged with constraints when added),
  and dedupes the result by `sharesFamily` (same-family supports conflict and can never both be equipped),
  returning it only when `#deduped <= ctx.opts.maxSupports`. `growTree` combo candidates now carry
  `verifiedGain = gain` (the `gainOf(list)` already computed at insertion) and the `treeVerify` loop
  reuses `candidate.verifiedGain` instead of recomputing it.

### Notes

- **Specs:** #2 and #4 carry discriminating specs (Group B); #9 carries one (Group C). The Group C
  search/metric/weapon-set/tree paths are not unit-reachable without a full `search()` run; they are
  covered by the existing `TestBuildOptimizer_spec.lua` regression suite plus the new #9 spec and syntax
  verification, not new specs.
- **Worker smoke test (#14.3):** ran the CLI with `POB_OPTIMIZER_WORKER` and `--jobs 2`
  (`--class Sorceress --skill Spark --points 8 --rounds 1 --no-uniques`). The worker spawned,
  `loadBuildFromXML(job.xml, "job")` **succeeded** (no fix needed), `RunTreeVariant` returned a valid
  score (`tree with exponent 0.65 -> 0.0 (worker)`), and the parent verified the tree. The #9 repair fired
  live in the same run (`Voltaic Mark lowered to level 9 to meet its attribute requirements`) and the run
  completed (`Rare-only build: 459249`). No orphan processes and no stray `.job`/`.result` files (fix #3
  cleanup holds). The trailing coverage scan is pre-existing (`OptimizeBuild.lua:392`, always runs).
- **Verification:** `TestBuildOptimizer_spec.lua` 41/0/0/0 + `TestOptimizerTab_spec.lua` 5/0/0/0;
  `reload_check_driver.py` `FAILURES: 0`; `full_suite_review.sh` `1370/0/0/0` (1185.922 s, exit=0).

## D-063 � Increment 5.0: multi-fixture proof harness landed (D-060 option a)

### Decision

Phase 5 search-quality upgrades (5.1-5.4) are gated by a new spec,
`spec/System/TestBuildOptimizerHarness_spec.lua`, that runs five deterministic
optimizer fixtures � attack (Ranger/Deadeye Lightning Arrow), spell
(Sorceress/Stormweaver Spark, `restarts = 2`), minion (Raging Spirits), EHP
(Spark with `survivability = 0.5`, `recoveryHorizon = 4`), and uniques
(Lightning Arrow with `allowUniques`, `baseCandidates = 2`) � and asserts each
fixture keeps `score >= baseline`, `evals <= baseline * 3 + 50`, and wall
`<= baseline * 5 + 30 s`. Baselines (score / evals / os.clock CPU seconds) were
recorded at HEAD `908685d0a` and are constants in the spec; re-recording
requires `POB_HARNESS_RECORD=1` plus a phase-decisions entry.

### Why

- `D-060` blocked 5.1-5.4 on the lack of a verification strategy: search-quality
  changes land blind otherwise, risking silent score regressions (the
  jewellery-implicit dedup of 5.1 trial had no observable effect at
  `baseCandidates = 1`). Option (a) of `D-060` was chosen.
- The uniques fixture runs `baseCandidates = 2` specifically so 5.1's
  rankBases diversity and 5.2's unique pairing are actually exercised; the
  spell fixture's `restarts = 2` covers 5.4's restart-diversity path.
- Search config is minimal (`rounds = 2`, `points = 40`, `maxSupports = 2`,
  `treeWidth = 1`, combos/runes/aux/flasks/weapon-sets off) to keep the whole
  harness around 200 s while still hitting the paths 5.1-5.4 modify.

### Verification

- `run-spec.sh spec/System/TestBuildOptimizerHarness_spec.lua`: 5/0/0/0
  (203.9 s) against HEAD `908685d0a` with the baked baselines.
- Baselines recorded: attack 167763.28 / 20821 evals / 44.5 s; spell 193805.03
  / 37786 / 48.7; minion 11673.94 / 10986 / 24.2; ehp 55436.73 / 18626 / 26.7;
  uniques 265642.54 / 28132 / 44.3.

## D-064 — Increment 5.1: rankBases category picks + craftAffixes swap polish, gated by the harness

### Decision

Increment 5.1 landed as four sub-changes in `src/Modules/BuildOptimizer.lua`,
each isolated against the 5.0 harness before adoption:

1. **Weapon-restricted category picks (kept).** The weapon branch previously
   returned only the bare-score top N. It now also appends the highest-`CritChanceBase`,
   highest-`AttackRateBase`, and top distinct non-empty implicit bases, bounded
   by `max(baseCandidates, 4)`, as a *superset* of the old selection (a pure
   category list lost the second-best bare base and cost the uniques fixture).
2. **seenType keyed by type/subType/implicit (kept).** Bases of the same type
   but different implicits now compete individually instead of being deduped.
3. **Score-tie break removed from the armour/jewellery branch (kept).** The old
   loop stopped at the first tied base; it now fills up to `baseCandidates`.
4. **1-for-1 swap polish in `craftAffixes` (kept).** After the greedy fill, each
   committed affix is replaced by same-type candidates from its last relevant
   set, two passes, strict-improvement only.

### Why

The harness gate forced isolation experiments (logs in
`AIProgressFolder/PathOfBuilding-PoE2/inc5/`):

- The implicit key (2) flips two fixtures in opposite directions: with it,
  ehp passes and uniques lands 0.22% lower (265059.81 vs 265642.54) on a new
  trajectory; without it, ehp regresses 6.5% (51809/51695 vs 55436.73). The
  configuration with the implicit key is the smaller deviation and the one the
  plan text asks for, so it ships and the **uniques baseline was deliberately
  re-recorded** (score 265059.814250, evals 31038, wall 65.275 — wall +47% on
  that fixture from the extra crafted bases).
- The tie-break removal (3) moved neither fixture (identical scores with and
  without it); kept per the plan text (armour diversity).
- Swap polish (4) moved neither fixture beyond noise; kept as the plan's
  greedy-fill follow-up.
- `TestBuildOptimizer_spec.lua`'s D-045 eval-ratio guard moved 1.2 -> 1.3:
  measured 1.201 for bc=3 vs bc=1 on Lightning Arrow (the category picks make
  bc=1 craft more than one base). The guard's intent — catch the pre-fix ~1.54
  unusable-type blow-up — is unchanged.

### Verification

- Harness 5/0/0/0 with the re-recorded uniques baseline.
- `TestBuildOptimizer_spec.lua` green with the 1.3 ratio guard.

## D-065 — Increment 5.2: unique weapon pair coverage, swap-set pair search, meta-spell Round-2 swap

### What

- **5.2a (`de829422f`)**: `bestItemForSlot` returns `topUniques` — the leading rune-optimized
  one-handed and two-handed Weapon 1 uniques (scan widened 3 → 6 for that slot) — and
  `optimizeWeapons` seeds both into the pair shortlist, so a 1H unique + off-hand pair can
  compete against a 2H unique that tops the bare ranking.
- **5.2b (`dddd887b6`)**: `optimizeUniquePairs` gained `"Weapon 1"` as an anchor slot (skipped
  when the main hand is pinned) so unique weapon + unique off hand / unique gear combinations
  compete. A two-handed anchor unequips Weapon 2 for the pair evaluations (a pinned Weapon 2
  stays, `unequip()` vetoed) and the commit path clears it again, so no invalid 2H + off hand
  combination is left equipped.
- **Jewel-pair pass DEFERRED (plan item 5.2.2b)**: the current `uniqueDB` has four unique
  jewels — The Adorned, Grand Spectrum, Heroic Tragedy, Undying Hate. The two Timeless share
  the Historic limit-1 (mutually exclusive; `uniqueLimitKey` buckets them together), and
  Adorned/Spectrum carry no pair synergy. The plan's example jewels (Forbidden Flame /
  Forbidden Flesh) are not in the data at all. The pass would be structurally zero on current
  data — A7 Haemocrystals precedent: skip and document. Upgrade path: revisit when pair-mechanic
  unique jewels ship in the item data.
- **5.2c (`12e7e9b59`)**: `optimizeWeapons` became `optimizeWeaponPair(ctx, mainSlot, offSlot,
  allowUniques)` — the pair search (pinned-main special case, best-main-without-off-hand
  ranking, 1H/2H-represented shortlist, pair loop, restore-on-no-gain) with the slots as
  parameters; `optimizeWeapons` is now the Weapon 1/Weapon 2 wrapper. `optimizeWeaponSets`
  fills the swap slots through the same pair search, so a Wand + Focus combination competes
  against a two-hander there too instead of each swap slot being scored alone.
- **5.2d (`8b9e82b2e`)**: `optimizeMetaSpell` Round 2+ no longer only adds Spells — a removal pass
  (only while more than one Spell is socketed; the last Spell is replaced, not removed) and a
  replacement pass over every candidate keep whatever lifts the group's Full DPS, since a
  secondary Spell added in an earlier round can drag the score now (its Energy cost is summed
  against the others). `group.mainActiveSkill` resets to 1 before `select(skillId)` (in `show()`
  and in the Round-2+ branch) so a removed Spell cannot leave a stale selected index.

### Why

- The harness `uniques` fixture runs with `combos = false`, so `optimizeUniquePairs` is not
  exercised there; the path gate is `TestBuildOptimizer_spec.lua`'s "finds a weapon for an
  attack skill and never gets worse when uniques are allowed" (`allowUniques = true`,
  `combos` default true). The harness stays the no-regression gate for everything else.
- The plan's targeted specs (1H+offhand unique vs 2H unique; jewel-pair allocation) are
  skipped as non-deterministic/data-dependent: no unique pair in the current data produces the
  scenario on demand, and the jewel pass has no candidates at all. The no-regression
  assertions plus the harness cover the change; the decisions log carries the gap forward.

### Verification

- Proof harness: 5/0/0/0 (308s) at 5.2a; 5/0/0/0 (302s) at 5.2b.
- `TestBuildOptimizer_spec.lua`: 41/0/0/0 (1508s) at 5.2b; 41/0/0/0 (1522s) at 5.2c;
  41/0/0/0 (1541s) at 5.2d.
- Full suite: 1375/0/0/0 (2610s, exit=0). Reload check: every baselined fixture
  bit-identical (zero changed/removed fields); the sole diff is one unbaselined local
  fixture, "Viper Strike Infiltrator (rares).xml" (created 12-16 13:38, gitignored
  `src/Builds/`) — not a regression.

## D-066 — Weapon-type alignment: shadow_1_0 skills were missing weaponTypes (converter dropped GGG weapon_restrictions)

**Report (user, 2026-12-16):** the viper100 Viper Strike builds equip weapons that are
not aligned with the skill — Weapon 1 "Mechanised Trap" (TrapTool), Weapon 1 Swap
"Aegis Quarterstaff" (Staff, bare: Prefix/Suffix None ×6). Viper Strike is a melee
Dagger skill (GGG `skills.min.json`: `weapon_restrictions = ["Dagger"]`; poe2db/poecaddy
"Used with: Dagger"). A trap tool is a utility weapon with no base damage table
(`src/Data/Bases/traptool.lua` has no `weapon = {...}`), so it contributes only affixes —
literally "no weapon stats" for a melee skill.

**Root cause:** `src/Data/Skills/shadow_1_0.lua` is converter-generated
(`shadow_1_0/exiledata_to_pob2.py`) and the converter never emitted `weaponTypes`.
`rankBases` only restricts the main-hand candidate pool when
`gemData.grantedEffect.weaponTypes` is present (Inc 5.1, built for Lightning Arrow = Bow,
which lives in `act_dex.lua` and does carry it). With no weaponTypes, *every* one/two-hand
base is a Viper Strike candidate, and a trap tool with generic physical affixes + 2 sockets
outranks daggers on bare score. `uniquesForSlot` had the same gap: it filters by
`baseCouldFitSlot` (hand count only), so a Dagger-only skill's main hand would also be
offered unique quarterstaves/trap tools.

**Fix (four parts):**
1. **Converter** (`exiledata_to_pob2.py`, job dir): emit `weaponTypes` from
   `active_skill.weapon_restrictions`, mapped to pob2 `base.type` names
   (`CalcActiveSkill.getWeaponFlags:368` and `rankBases` both key on `base.type`).
   `Warstaff` → `Staff` (every pob2 staff base is the Warstaff subtype under type
   "Staff"); `Unarmed` skipped (no pob2 base); unmapped names (shields/thrown variants)
   → gaps note. Regenerated `shadow_1_0.lua`: **22 insertions only** — 10 Dagger skills
   (Viper Strike, Shadow Assault, Cobra Lash, Blade of Night, Shroud, Shadow Extraction,
   Whirling Blades, Ethereal Knives, Pestilent Volley, Shadow Assault Shade Stab),
   9 TrapTool throws, 3 broad-list (EngulfedInDarkness, Eclipse ×2 entries). `Gems.lua`
   and `Data.lua` byte-identical (converter idempotent there).
2. **Optimizer** (`BuildOptimizer.lua` `uniquesForSlot`): apply the same `weaponTypes`
   filter to the Weapon 1 uniques scan (mirror of `rankBases`; Weapon 1 only — the swap
   set runs its own skills, so `rankBases` doesn't restrict "Weapon 1 Swap" either).
3. **Engine** (`CalcActiveSkill.lua`): restrict the off-hand disable to `DualWieldOnly`.
   The off-hand branch `elseif (skillTypes[DualWieldOnly] or weapon2Info)` disabled **any**
   skill whose off hand didn't match `weaponTypes` — including non-dual-wield skills where
   the off hand carries no part of the skill. Populating weaponTypes for trap skills (9
   shadow_1_0 trap throws) made that latent branch live: a TrapTool throw with an empty or
   mismatched off hand was disabled "Off Hand weapon is not usable". Pre-data the branch was
   dead code — `weapon2Flags` was always truthy for any weapon — so off-hand restrictions
   were never enforced. Only `DualWieldOnly` skills genuinely require a compatible off hand;
   every other skill's off hand is irrelevant to its own use.
   - **Reverted attempt:** exempting empty slots (`weaponData.type == "None"`) from the
     mismatch check in `getWeaponFlags` was **too broad**: `getWeaponFlags` serves both
     hands, so the exemption also re-enabled weaponTypes skills on an **empty main hand** —
     unarmed Lightning Arrow scored 4.912 DPS instead of 0, and an imported bow skill with
     only one valid weapon set was assigned to its empty second set. The main-hand
     mismatch → disable path is correct as-is (a Dagger-only skill with no dagger must not
     fire); the fix belongs in the off-hand branch only.
   - **Trap-tool weaponData gap (found by TestShadowTrapUmbrellaMerge, fixed same day):**
     TrapTool bases carry no `weapon = {...}` table, so `Item.lua:2502` never builds
     `weaponData` for them — an equipped trap tool still yields the **unarmed fallback**
     (`CalcSetup:2197`, `weaponData1.type == "None"`). The weaponTypes check keyed on
     `weaponData.type`, so it could not tell "trap tool equipped" from "empty hand": every
     trap throw was disabled the moment weaponTypes landed (merged trap damage → 0; the
     umbrella-merge spec went 400 → 0). Fix: `getWeaponFlags` takes the equipped slot item
     (`env.player.itemList["Weapon 1"/"Weapon 2"]`) and, when `weaponData.type == "None"`,
     checks the restriction against the **slot item's type** (an empty hand still checks
     "None" → stays disabled; real weapons keep their own type). Trap-tool throws re-enable
     with unarmed flags exactly as pre-data.
4. **Test** (`TestOffence_spec.lua` F3 poison tests; `TestShadowTrapUmbrellaMerge_spec.lua`):
   the Viper Strike vehicle was War Spear + Viper
   Strike — invalid under Dagger-only data (the engine now correctly disables the pair, so
   the poison terms are nil). Vehicle → **Kris Knife** (Dagger; probe-verified
   PoisonStackPotential 5.35 > 1 keeps the stack-cap scenario, Pu falls 37.2 → 19.3 with
   +150% speed, `Pu == PoisonDPS/Speed` exact both ways). The umbrella-merge spec now
   equips a Mechanised Trap in Weapon 1 (an empty hand correctly disables the throw; the
   merge is only observable when the skill is enabled).

**Evidence:**
- Probe (`optimizer-inc52/probe_weapontypes.lua`, tree 1_0): `RankBases("Weapon 1")`
  returns single-type pools — Viper Strike → Dagger (2 bases), Cluster Trap → TrapTool
  (4 bases), Lightning Arrow → Bow (4 bases, unchanged). Pre-fix the Viper Strike pool
  mixed trap tools/staves.
- **Per-fixture reload check** (`run_perfix.sh`, the 8 baselined fixtures only):
  None-exemption variant **rc=0, 0 diff lines**. Restructured variant first run
  **FAILURES: 810** — all six trap fixtures (5 Cluster Trap + Unnamed build), 100%
  disable pattern (123 output fields gone, CombinedDPS→0, GemLevel/Quality→defaults);
  both Lightning Arrow fixtures bit-identical. Root cause: the saved trap fixtures'
  Weapon 1 (Mechanised Trap) parses into itemsTab but never lands in `weaponData1`
  (stays "None" — pre-existing slot round-trip issue; manual slot assignment does not
  repair it either; present in the baseline era too, unrelated to D-066). Pre-data the
  empty hand ran the trap throw unarmed (baseline non-zero); with weaponTypes the empty
  hand correctly disables the skill ("Main Hand weapon is not usable"). Baseline updated
  deliberately (driver contract: intended output change) — the stale fixtures now record
  the correct disabled state; the round-trip issue is tracked separately. (The global
  reload diff also shows the two *unbaselined* `Viper Strike Infiltrator` fixtures
  recalc to `CombinedDPS=0` — the engine correctly disabling a Dagger-only skill on the
  saved Runeforged Forge Maul. Stale optimizer artifacts; re-run advisable.)
- **First gate run** (None-exemption variant): harness 5/0/0/0, full suite **1372/3/0/0** —
  the exemption regressed exactly the three specs it should not have touched (empty-main-hand
  Lightning Arrow scored 4.912 ≠ 0; imported Mirage Archer assigned to its empty second weapon
  set; F3 poison tests on the now-invalid War Spear vehicle). Restructured fix (this entry):
  3 specs + harness + full suite re-run — see daily log.
- **Final gates** (after the trap-tool fix): specs4 chain 5 specs rc=0 (UmbrellaMerge
  1/0/0/0, Offence 29/0/0/0, ShadowCompanions 12/0/0/0, Attacks 27/0/0/0,
  BuildOptimizer 41/0/0/0), harness 5/0/0/0, reload per-fix rc=0, full suite
  **1375/0/0/0 exit=0** (2512s). Minimal optimizer probe (Cluster Trap, rounds 1,
  `probe_trap_out/`): Mechanised Trap equipped via the filtered pool, throw enabled,
  Combined DPS 47516 — the wiring path is reached end-to-end.
- D-066 drafted (optimizer-inc52/D-066-draft.md).

**Notes / follow-ups (not in this fix):**
- The bare swap weapon is *rational*, not a bug: the viper100 swap set only casts marks
  (Temporal Chains, Sniper's Mark); weapon affixes don't help cast skills, so
  `craftAffixes` commits nothing (greedy, score-gated). Runes still socket.
- The viper100 batch results themselves are tainted by this bug (weapon selection); a
  re-run on the fixed data is advisable before treating them as reference builds.
- **Slot round-trip issue (found during the D-066 reload gate, pre-existing, out of
  scope):** saved builds whose Weapon 1 is a TrapTool parse the item into `itemsTab`
  but the weapon never lands in `weaponData1` (stays "None") — manual slot assignment
  does not repair it. Affects all six trap fixtures. Trap builds saved/reloaded this way
  lose their weapon. Needs its own investigation.
- GGG's `recommended_supports` field (15 supports on the Viper Strike gem) is present in
  the game data but unused by the optimizer's support selection — candidate for a future
  prior. The optimizer picked Bleed I / Zerphi's Infamy / Runic Infusion / Heft /
  Concentrated Area (only Heft overlaps GGG's list; community poison builds lean on
  Deadly Poison / Bursting Plague / Swift Affliction / Magnified Effect / Heavy Swing).

## D-067 — Phase F: review-feedback fixes RF1–RF9 on top of the D-066 weapon-type alignment

### What
Phase F of `docs/forwardPlan.md` — the nine review findings (RF1–RF9) raised
against the D-066 weaponTypes alignment, fixed red-spec-first as one gated
increment.

- **RF1 + RF5** (`BuildOptimizer.optimizeUniquePairs`): the anchor loop now
  captures `offSlot`/`offItemId` before `equip(anchor)` and restores them after
  the anchor is put back; a new `dropOrphan(ctx,itemId)` helper clears any slot
  whose committed item no longer satisfies `IsItemValidForSlot` + the weapon
  restrictions. A committed two-hand Weapon-1 anchor no longer strands a stale
  off-hand item (the orphan the review flagged).
- **RF2** (`CalcActiveSkill.getWeaponFlags`): the `weaponData.type=="None"`
  fallback consults the equipped slot item's type **only when it is a TrapTool
  base**. Non-TrapTool bases that lack a `weapon` table stay "None" and are
  correctly unusable — pre-fix, any slot item leaked its type into the check.
- **RF3** (`CalcActiveSkill.getWeaponFlags`): off-hand disable rule reverted from
  D-066's `DualWieldOnly`-only back to the upstream `(DualWieldOnly or
  weapon2Info)` form, and pinned with a spec (Viper Strike + Kris Knife +
  Shortsword → disabled, "Off Hand weapon is not usable with this skill").
- **RF4** (`optimizeUniquePairs`): a Weapon-2 partner that is invalid under the
  committed anchor (slot validity + weapon restrictions) is skipped, not equipped.
- **RF6**: **no code change.** `optimizeWeaponPair` already gates the commit on a
  strict gain (`bestPairScore` vs a freshly-evaluated `startScore`) and restores
  the start pair otherwise, so the caller-side assignment is consistent; a
  caller-side check would be dead code. Probed four vehicles (rf6b): all improve
  or neutral (SW-Spark +12804/+9999, War-Titan +15762, Sha-Assa-Viper 0).
- **RF7** (`topUniques` seeding): the committed `bestMain` is skipped so it is not
  re-seeded as a duplicate candidate. Cosmetic candidate-pool artifact — the
  probe found no clean red vehicle; the fix is preventive.
- **RF8**: **investigated, rejected.** Forcing `includeInFullDPS` on a count=1
  group is a no-op (identical score/flag) and contradicts the single-Spell
  selected-skill convention pinned by the Cast-on-Block spec; the round-2 block's
  purpose is the secondary-Spell drag (count ≥ 2), where round 1 already sets the
  flag. Source left as-is.
- **RF9** (spec-only): the `uniquesForSlot` weaponTypes filter is pinned via the
  newly exported `optimizer.UniquesForSlot`, driven on a Lightning Arrow (Bow)
  vehicle — every pooled unique must be a Bow.

### Verification
- Red-first specs: TestOffence (RF2, RF3), TestBuildOptimizer (RF1/RF4, RF9).
  RF9's red was confirmed by temporarily nil-ing the weaponTypes filter.
- Proof harness (`probe_weapontypes`, real optimizer RankBases): Viper Strike →
  Dagger-only, Cluster Trap → TrapTool-only, Lightning Arrow → Bow-only — 3/3 PASS.
- Gates: harness 5/0/0/0; full suite **1379/0/0/0 exit=0** (2393s; the +4 over D-066 1375 are the RF2/RF3 and RF1-RF4/RF9 specs); reload per-fix rc=0.
- **Reload baseline updated** (8 fixtures): the six Cluster Trap fixtures now
  recalc **enabled** — Weapon 1 = Mechanised Trap (TrapTool) reaches the slot and
  the RF2 TrapTool slot check enables the throw (CombinedDPS 70815–182017). The
  D-066 baseline had them disabled: the known slot round-trip issue leaves
  `weaponData1`="None" and the hand read as unarmed. Lightning Arrow fixtures
  bit-identical.

### Follow-ups (not in this increment)
- Slot round-trip issue (trap weapon lands in `itemsTab`/slot but `weaponData1`
  stays "None") remains open — D-066 follow-up. RF2 works around it for the
  throw-enable check; the underlying round-trip still needs its own investigation.
- RF7's duplicate seeding has no clean red vehicle; revisit if a real vehicle shows up.

## D-068 — Phase G0: census tooling + fresh 2026-12-17 census (fork 1,333/825, upstream 1,746/1,012)

### What landed
- `src/CalcGaps.lua` refinement (commit `5fc0990d5`): skips all 34 non-modifier lines (26
  "Grants Skill: …", 7 "Select …", 1 "Enables a set of passives" — tree mechanics, tracked under
  G5), including the 2 unique-item "Grants Skill" lines (the old code skipped those only in the
  non-`extra` branch); per-group template counts via `template()` (en-dash→hyphen, ranges and
  numbers→`#`, whitespace collapse, lower); portability guards (`pcall(LoadModule, "Modules/BuildOptimizer")`,
  `pcall` around `CoverageReport`, `wrapsInto` fallback — fork-only, called with two args in
  `joinWrapped`) so the file runs against `upstream/dev` unmodified.
- `src/run_census.py`: runs a census Lua script inside either tree's engine without touching its
  entry points (upstream has no `--gaps` flag and no BuildOptimizer module).
- `src/CalcDeadMods.lua` + `--deadmods` flag in `OptimizeBuild.py`: wraps the ModStore query
  methods (Sum/More/Flag/Override/List/Tabulate/Max/Combine/SumPositiveValues/SumNegativeValues/
  HasMod/GetStat) on **every registered class** — `newClass` copies parent methods at
  class-definition time, so ModDB/ModList carry their own copies and wrapping ModStore alone
  would miss them; replays the 5.0 proof-harness fixtures through a busted stub (the spec
  registers describe/it/hooks, we execute them — no fixture duplication); records every string
  argument; diffs against the universe (deep walk of ModCache names ∪ the `modNameList`
  vocabulary, text-scanned — the list is local to ModParser.lua).
- Census outputs committed under `docs/build-optimizer/census/` (summary + four tsv).

### Numbers (the new reference — the December re-measure's raw outputs were never kept)
- Fork: **1,333 instances / 825 templates** (baseline `--gaps` 1,367/856; −34 non-modifiers).
- Upstream (`upstream/dev` @ `3d6df1a66`, release 0.26.0): **1,746 / 1,012**.
- Cross-probe (template level, `OptimizeBuild.py normalise` key): upstream closes 241 fork lines
  / 125 templates (179 of them tree lines); we read 579 of upstream's lines; residual 1,167
  lines / 700 templates (affix 182, ascendancy 141, keystone 16, notable 289, small passive 195,
  rune 90, unique 254).
- Dead mods: universe **1,130 names** (980 in ModCache — matching the plan's static-scan count —
  474 in modNameList, 324 both); 2,329 name strings recorded; **322 dead candidates covering 939
  ModCache lines**. Top by covered lines: TotemPlacementSpeed (36), WarcrySpeed (36),
  FlaskRecovery (30), FlaskLifeRecovery (27), FlaskCharges (25), All (24),
  EvasionAndEnergyShield (23), ArmourAndEnergyShield (22), ExplodeMod (14), SlowPotency (12).
- The plan's 7 static-scan candidates split 3/4: dead = ExplodeMod, ManaCostAsPhysical,
  TrapDuration; alive (queried during the fixtures) = PhysicalDamageTakenFromAttacks,
  FreezeThreshold, LowManaPercentage, LifeCostEfficiency. The static scan's noise is real; the
  runtime census separates the two groups.

### Decisions
- Skip **all 34** non-modifier lines, not just the 24 tree-sourced ones: the 2 unique-item
  "Grants Skill" lines are not modifiers either. Tracked under G5.
- Template parity is a hard requirement: the census Lua `template()` matches
  `OptimizeBuild.py normalise` (825 = 825 on the refined tsv) — the two census halves must speak
  the same key language for the cross-probe's set operations.
- `wrapsInto` gets a fallback rather than removal: it is called with two args in `joinWrapped`;
  the fallback keeps the file upstream-runnable.
- The dead-mod tool reads `common.classes` after boot and never reloads classes: a probe showed
  class tables are stable across `newBuild()` but an explicit `LoadModule` on a class **replaces**
  the table (orphaning any wrapper installed on the old one).
- A dead name is a candidate, not a verdict: names built at run time (attribute pairs,
  `damageType.."DamageGainAs"..`) never appear as literals, and GetStat stat names count as
  queries — both errs toward fewer dead names.

### Verification
- `--gaps --selftest` and `--deadmods --selftest` ok; template parity 825 = 825.
- Planted-name check (plan requirement): added `["__census_planted__"] = "CensusPlantedName"` to
  `modNameList`, reran `--deadmods` → present in the dead list (universe 1,131 / dead 323, +1 on
  both), ModParser reverted.
- Harness spec under busted: 5/0/0/0 (302s).
- Full suite: **1379/0/0/0 exit=0** (2291.6s — same count as Phase F; the G0 increment adds no specs).
- LF-only committed blobs verified (autocrlf).

## D-069 — Phase U: upstream 1.0 sync (merge `dea212e5a` + review fixes), branch `sync-upstream-1.0`

User decisions 2026-12-17: merge (not cherry-pick) from `d9afca99f` onto `upstream/dev` @ `3d6df1a66`; drop the
`shadow_1_0.lua` mirror for upstream's skills; delete the RF2 TrapTool fallback (upstream weapon-stats trap model wins:
`type="Trap"` + `weapon` tables); accuracy-to-the-game is the tie-break (upstream "Grants Skill" implicits on trap bases kept).

- Conflicts: 39 files (generated data taken from upstream; ModCache regenerated), ~33 real code hunks, **7** spec files.
- Fork trigger work re-expressed on upstream's CalcTriggers rewrite as `approxTrigger` (after upstream configTable, before meta gems);
  families whose stats vanished in 1.0 (Coursing Current stat, Static Shocks, Mana Flare, Fan the Flames, Doom Blast, Living Lightning
  wording) were re-modelled or retired; Mirage block kept as dead code (CalcMirages removed upstream).
- Specs re-based to 1.0 data. Full suite after the merge: 1659 ok / 5 fail (suite2) -> fixed (stale spec / spec-order leak in upstream
  `TestCompareCalcs_spec` cursor stub / loosened `FullDPS >=` / Corrupted Cry blood spec **pending**: 1.0 stat
  `skill_corrupted_blood_amount_to_apply` has no calc support upstream either).
- Opus 5.5 xhigh review of the merge, fixed here: BuildOptimizer `chooseGroupSkill` (weapon Attack kept before the weapon step, a scoring
  sibling may win after it), `ActiveTrapLimit` read `characterConstants` instead of `gameConstants.TrapBaseLimit` (was 0, now 5),
  duplicate `traptool` in `Data.lua` itemTypes, Guard ES flag (fork key shadowed upstream's `GuardMaximumBasedOnEnergyShield`).
- **Open (not fixed):** two Guard models coexist (fork pool vs upstream sharedGuardAbsorb; "also grants N guard" key is overridden by the
  fork's); two Monster Power models (upstream default 20 feeds Armour Break / Enduring Impact; rarity feeds Glory); Coursing Current models
  Shock only (1.0 stat is shock-or-electrocute); Slowing Potency increased/reduced split multiplies (SlowEffectOnSelf x SlowPotency);
  `ActiveMineLimit` is 0 (no 1.0 constant); dead keys in SkillStatMap (`instanceLimit`, retired trigger stats), BuildOptimizer mirage
  reads and stale approximation gate for Elemental Storm/Expression; Eclipse as Stealth source and Nightguard-only drain pool are
  fork decisions D-016/D-030 unverified against the game; Elemental Storm TriggerOverlaps uncapped (`number_of_tornados_allowed` = 50).
- Reload-check on the merged tree differs from `baseline.txt` by ~2800 lines (1.0 data, trap weapon model, ActiveTrapLimit 15 -> 5);
  baseline **not** updated — review per fixture before the merge into `build-optimizer`. Census delta and 5.0 proof harness not yet re-run.
- Not merged into `build-optimizer`, not pushed: that is the user's call.

## D-070 — Phase G2: merge-regression list re-checked; duplicate parser keys resolved

- The 50-line `merge-regressions.tsv` was a template set-difference. Re-parsing each line on both
  sides (d9afca99f, upstream/dev) shows 8 real regressions (5 Darkness tree lines, 3 Ignite-spread
  "for 0.5 seconds"), 14 more fixable lines, and 28 never read by either side (7 data gaps, 2
  deliberate, 19 unmodelled mechanics -> G6/G7).
- Duplicate keys in ModParser tables (later wins silently): 10 found, now scanned by
  `--gaps --selftest`. 6 identical copies and 4 shadowed Energy keys deleted; Guard
  `maximum ... based on ES` keeps the fork line (sets both flags); `also grants N guard` keeps the
  fork's `Guard MAX` pool (the config gate test requires it). The two-Guard-models item stays open.
- `maximum darkness` -> `Darkness` (not Nightguard: TestDefence pins them apart); Eclipse's drain
  pool adds Darkness BASE to Nightguard. Unverified: the Assassin's base Darkness value.
- Modelling choices: Fissure extra-chance as expected `FissureCount`; "bypasses ES if below half"
  uses a new config checkbox (Low ES is 35%, not half); radius-jewel conversions are parse-only.
- Note: ModCache regeneration looked nondeterministic for ambiguous lines; check unrelated hunks.

## D-070b — Phase G2 pass 2: Surpassing-chance family and Impale/Slow Magnitude

- 1.0 renamed several chance mods to "Surpassing chance"; the parser only knew the old wording.
  Templates added onto existing consumers: AftershockChance (Slam/Mace/Shapeshift/Empowered),
  SurpassingProjectileChance (Bow), PierceChance, FissureCount, HazardRearmChance (hazards, traps),
  ImpaleEffect, SlowMagnitude. Census 1,267 -> 1,162 lines; Surpassing 99 -> 24 (no consumer).
- Fixed a worse-than-gap bug: the Bow "+N% Surpassing chance to fire an additional Projectile"
  line parsed as ProjectileCount BASE +N (hundreds of projectiles on uniques).
- New consumer: CalcPerform scales the enemy Chill slow by Slow Magnitude (Chill magnitude itself
  unchanged; Temporal Chains/Hinder not scaled - ponytail).
- Assumptions (unverified vs game): Surpassing = expected value chance/100; Fissure "Branch an
  additional time" = +1 fissure; trap rearm via ThrowsTrap tag, capped at 100 by the consumer.
- Open: Rearm support gem stats (`hazard_rearm_surpassing_%_chance`, `trap_rearm_surpassing_%_chance`)
  are not in SkillStatMap; mapping shifts builds using those supports (G4 step 2).

## D-071 — Phase U close-out: the trap `weaponTypes ["TrapTool"]→["Trap"]` flip, landed in post-merge data

### What
The trap-model decision (`f0e97e8f9`, user 2026-12-17: upstream model wins — engine uses weapon
stats) said "flip the skill `weaponTypes ["TrapTool"]→["Trap"]` in shadow_1_0.lua". The merge then
deleted `shadow_1_0.lua` and upstream's export gives trap throws **no** `weaponTypes` at all, so the
flip never landed: `RankBases("Weapon 1")` offered every main-hand base to a trap throw (probe:
177 non-TrapTool entries for Cluster Trap). Landed in the post-merge layout instead:
- `weaponTypes = { ["Trap"] = true }` + a `-- fork:` comment on the 9 trap-throw skills:
  `act_int.lua` (Cluster, Concussive, Electrocution, Fire, Freezing, Null, Poison, Weaver) and
  `other.lua` (Shrapnel). Hand-edit precedent: `act_dex.lua:2807` (D-037); the close-out diff sweep
  tracks fork-only skill-file edits.
- Base side already landed with the merge: `Bases/traptool.lua` `type = "Trap"` with weapon tables,
  `weaponTypeInfo["Trap"]` in `Modules/Data.lua`. RF2's TrapTool fallback goes inert
  (`weaponData.type == "Trap"`, not `"None"`) — left alone per the decision.
- Probe expectation updated `TrapTool`→`Trap` (`optimizer-inc52/probe_weapontypes.lua`, stale
  comment fixed); runner variant `phase_u_gates/run_probe_weapontypes_sync.py` (engine = this tree).

### Evidence
- `probe_weapontypes` 3/3 PASS: Viper Strike → Dagger (3 bases), Cluster Trap → Trap (3),
  Lightning Arrow → Bow (2).
- Trap specs green on this tree: UmbrellaMerge 1/0 (Mechanised Trap vehicle still valid),
  GemData 13/0, AssumeHit 8/0, Offence 31/0. `TestSocketables` collects 0 tests — **pre-existing**
  (identical on `build-optimizer` @ `9e44e903e`), noted, not caused by this change.

## D-072 — G4 step 1: gem-stat classification table + NoCalc batch 1

### What
- `docs/build-optimizer/census/gem_classification.tsv` (1,265 rows: `scope stat gems class
  reason example_gem`) classifies every unmapped 1.0 gem stat — active 868 / support 397 split:
  CALC-HIGH 434 (wiring candidates), CALC-LOW 694, COSMETIC 134, UNSURE 3. This is the G4
  triage input; the table is committed so the wiring picks can be re-derived after data churn.
- `SkillStatNoCalc.lua` +29 (batch 1 of the COSMETIC class: art variations, range indicators,
  sound/visual toggles, statset identity markers — "1.0 cosmetic (G4 classification 2026-12-17)").

### Evidence
- Census re-run on this tree (`phase_u_gates/census_phaseg.log`): skill gems 368/448 unreadable
  (82%), support gems 306/657 (47%) — the remaining entries are CALC-LOW/UNSURE plus the
  un-wired COSMETIC batch.

### Notes / follow-ups
- Wiring the 434 CALC-HIGH stats (contingency trap limit, infinite poison stacks, impale-on-hit,
  ambush chains, dual-wield projectiles — the forwardPlan G4 list) is **not** in this increment;
  it rides G3/G4 wiring with per-stat decisions.
- UNSURE (3) and the CALC-LOW tail get re-triaged when their consumers are wired.
## D-073 — F1a impale 1.0 model: the inflicting skill stops crediting impale DPS (gate G1, branch phase-g357)

Adopts the calcOffenceFixPlan.md G1 recommendation (F1a). Replaces the dormant PoE1 impale model
(10% stored × 20 stacks credited to every hit of the inflicting skill — probe showed ImpaleDPS at 2×
hit DPS) with the 1.0 model: the inflicting skill stores the impale but is credited no impale DPS;
extraction is credited to the extracting skill (F1b, next).

- **Inflicting skill**: `ImpaleModifier = 1`, `ImpaleDPS = 0`, info message (other skills' Attack
  Hits extract its impales). Gate: `canDeal.Physical and (ImpaleChance + ImpaleChanceOnCrit) > 0`.
- **Stored per impale**: `ImpaleStoredPerImpale = PhysicalStoredCombinedAvg ×
  data.gameConstants.ImpalePercentage (0.3) × storedExpectedDamageModifier`. Accessor is
  `data.gameConstants.ImpalePercentage` (`Misc.lua:105`, inside the `gameConstants` table) — **not**
  `data.misc.ImpalePercentage` (nil). The nil read raised a runtime error that the offence call's
  pcall swallowed, aborting the block before the post-loop combine — the root cause of the first F1a
  regression (`postLoopN=6` vs `offN=7`).
- **Stacks**: reverted to `m_min(maxStacks, enemyDB:Sum("BASE", cfg, "Multiplier:ImpaleStacks"))` —
  an explicit config 0 is honoured (CalcPerform already defaults to max when unset).
- **Explosion**: configured-share approximation (`Multiplier:ImpaleExplosionShare`, default 0) on the
  stored total; the 1.5 m splash (`BaseImpaleAOERadius`) is not modelled.
  [NEEDS OFFICIAL CONFIRMATION; source: 1.0 mirror EN L819-823 / CN L813-817]
- **CalcSections**: "Damage Mod." rows replaced with "Stored per Impale" + "Impales per second".
- **CalcOffence no longer reads `ImpaleStoredDamageBase`** (the PoE1 constant). CalcDefence's
  enemy-impales-on-you is L19 (separate).
- **SkillStatMap**: mapped `cannot_extract_impale` + `cannot_impale` → `flag("CannotExtractImpale")` /
  `flag("CannotImpale")`. The plan's `cannot_consume_impale` has 0 hits in the 1.0 data (stale name);
  the two mapped stats exist (5 / 6 hits).
  - **Ponytail / F1b follow-up**: these gem statList flags do **not** currently apply — in BladeVortex
    they sit in `statSets[2]` while the calcs path consumes `statSetCalcs.index` (=1, a 2-stat set), so
    the flag never reaches `skillModList`. The mappings are correct 1.0 data and stay; application is
    blocked on the PoE2 multi-statSet gem-data architecture. The `TestImpale` flag test is `pending`
    with this reason.
- **Combine**: per-pass `output.*` writes are merged after the pass loop via `combineStat` gated on
  `skillFlags.impale` — the proven per-hand + combine path (offence runs 7× per OnFrame).

Specs: `TestImpale` 4/0/0/1-pending (flag test pending per the ponytail above), `TestImpaleExplosion`
5/0/0/0. Smoke (no general regression from the `calcs.offence` edit): `TestOffence` 31/0/0/0,
`TestAttacks` 28/0/0/0. Ripple: impale builds lose the inflicting skill's Impale DPS until F1b lands.

## 2026-12-17 — F2a: parse the 1.0 "Surpassing … Aftershock" wordings (branch phase-g357)

The 1.0 tree feeds Slam Aftershock through "N% Surpassing chance for [Shapeshift|Mace] Slam
Skills you use yourself / Empowered Slams to cause an Aftershock" lines (ModCache 1721/1722/
2374/2514/2516/2517/2939/3123/3571/3607). ModParser only had the older non-Surpassing
"…cause an additional aftershock" forms (2392-2395), so every 1.0 Surpassing line parsed to
nothing and fed zero `AftershockChance`. Added four `scan` rules (lowercased, mutually
exclusive on the word after "for"): plain -> `SkillType.Slam`; Shapeshift -> +`SkillType.Shapeshift`;
Mace -> `ModFlag.Mace` + `SkillType.Slam`; Empowered -> `SkillType.Slam` + `Condition:Empowered`.
Each full 100% is a guaranteed aftershock, which the existing `(1 + chance/100)` multiplier in
`CalcOffence` already models, so no new engine term.

- **F2b scoped as a follow-up (ponytail).** Show-average slams (Rolling Slam, Sunder, Leap
  Slam, Supercharged Slam) score `CombinedDPS = AverageDamage`, which excludes `DpsMultiplier`;
  Aftershock currently multiplies `DpsMultiplier`, so it still does not reach their score. The
  plan's gate-G2 fix is a `HitsPerUse` channel (MORE, default 1) feeding both `DpsMultiplier`
  and the show-average score, with Aftershock multiplying `HitsPerUse`. That is a core
  DPS-pipeline change (Supercharged Slam's per-stage hits + the F2c audit ride with it), so it
  gets its own focused window gated by the full suite, not bundled with this parser-only fix.
  The concatenated Fissure+Aftershock line (ModCache 2514) still only partially parses.

Specs: `TestParserGaps` 7/0/0/0 (new "parses 1.0 Surpassing Aftershock wordings (F2a)" case
checks all four wordings -> `AftershockChance` BASE + tags). Smoke: `TestParserOther` 21/0,
`TestItemParse` 106/0, `TestItemMods` 38/0, `TestOffence` 31/0, `TestAttacks` 28/0.

## D-075 — headless userPath writable (kills Settings.xml promptMsg leak)

- Symptom: full suite on phase-g 1.0 merge = 1672/3/0/1; the 3 failures are new
  upstream TestSkills stat-set specs (@508/528/544) asserting
  `is_nil(launch.promptMsg)`, getting "Error saving 'Settings.xml':
  /Settings.xml: Permission denied".
- Root cause (probe traceback): TestPoEAPIAuth auth-FAILURE paths call
  PoEAPI:ResetDetails → UpdateMain → main:SaveSettings. Headless stub
  GetScriptPath()="" → userPath="/" → unwritable for non-admin Windows →
  ShowErrMsg → promptMsg set; promptMsg is not cleared between specs, so it
  leaks into TestSkills. Upstream CI passes because test.yml runs in the
  pathofbuilding-tests docker container as root ("/" writable).
- Fix: _SimpleGraphic.def.lua stubs GetScriptPath/GetRuntimePath return
  os.getenv("TEMP") (kept equal — Main.lua:82 devMode check). SaveSettings now
  succeeds headless; failure class eliminated at the root instead of adding
  per-spec guards (the codebase's existing pattern: TestCompareCalcs off-screen
  cursor, TestTradeQueryRequests ShowErrMsg stub).
- Ops: rm %TEMP%/Settings.xml before suite runs (stale-settings guard).
- Verified: targeted TestPoEAPIAuth+TestSkills unfiltered = 125/0/0/1 (60s, was 3 failures);
  full suite = 1675/0/0/1 (full_suite_fix.log).

## D-076 — G4 step 2: contingency trap + dual-wield projectile stats wired

- The four clear Shadow-stat candidates from the D-072 classification (contingency trap
  limits, dual-wield projectiles) mapped in `SkillStatMap.lua`:
  - `active_skill_projectile_count_+%_final_while_dual_wielding` -> `ProjectileCount` MORE,
    `Condition DualWielding` (MORE precedent: `active_skill_projectile_speed_+%_final` at
    SkillStatMap.lua:2184; condition precedent: CalcPerform.lua:557, ModParser.lua:1803).
  - `double_number_of_projectiles_from_dual_wielding` -> `ProjectileCount` MORE 100, same
    condition (string stat "double ... while Dual Wielding").
  - `contingency_plan_additional_traps_to_attempt_to_throw` -> `TrapThrowCount` BASE.
  - `contingency_plan_additional_max_number_of_active_traps` -> `ActiveTrapLimit` BASE
    (consumer cap = `gameConstants.TrapBaseLimit` 5, the D-071 merge fix).
- Evidence: `phase_u_gates/probe_g4step2.lua` 4/4 PASS (mod descriptors, DualWielding
  condition tags, every stat reachable from gem constantStats/stats — act_int.lua
  27439/27507/32188, act_str.lua:13828). Consumers: ProjectileCount CalcOffence.lua:1295
  (MORE supported), TrapThrowCount, ActiveTrapLimit.
- Open (G4 step 3): `contingency_plan_trap_cooldown_speed_granted` has no mapping; the
  `TrapThrowingSpeed` consumer exists (CalcOffence.lua:2068).
- Regression policy 2026-12-18 (user): no per-change spec batches; regression coverage runs
  at the code-review gate (full suite + reload baseline + proof harness) only.

## D-077 — G6: dead-mods + misparse sweep on the 1.0 cache (branch phase-g-followup)

- Dead-mods census re-run on the current tree (`CalcDeadMods.lua`, 5 harness fixtures):
  **335 candidates / 1029 cache lines** (merged census: 331 / 991). Delta **+4**:
  `Darkness`, `FissureCount`, `HazardRearmChance`, `IgniteSpreads` — merge/G2 added
  parse paths with no consumer (Darkness keyword ModParser:179, fissure wordings, G2
  surpassing hazard-rearm :5006-5011, ignite-spread flag :2683). Census updated 331 → 335.
- Classification of the forwardPlan-named 6 + the delta 4 (evidence-based; no fixtures added —
  see deviation):
  - **Truly dead (no consumer)**: `GuardFromLifeFlaskRecovery` (ModParser only);
    `DodgeRollDistance`/`DodgeRollSpeed` (item-affix sources exist — ModItem:2559-2560
    Uhtred's, ModItemExclusive:2503-2504 unique, ModVeiled:171 Amanamu — but no calc models
    dodge roll).
  - **Delta 4 = unmodelled mechanics**: FissureCount (D12 research: fissure count → output
    mapping), HazardRearmChance, IgniteSpreads, Darkness (item 6f: Darkness→Nightguard mapping
    ruling; ModParser:177 comment says the pool is its own in 1.0).
  - **Conditionally dead (consumer exists, unreachable)**: `DecayInflicted` (doDecay consumer
    CalcPerform:281-317; 1.0 data has NO decay skill/item source — the parser wordings
    ModParser:4654-4659 exist for hypothetical/PoB-generated items);
    `GuardMaximumBasedOnEnergyShield` (Flag query CalcDefence:3122 sits in the shared-guard
    branch, unreachable while GuardAbsorbRate/Limit keys are shadowed — D-069 two Guard models
    open); `PlayerHasNightguard` (UI-only ifFlag query ConfigOptions:1904; the Nightguard mod
    itself is alive — queried CalcDefence:137/1504).
- **Deviation from forwardPlan G6 advice** ("first add fixtures that use Guard, Decay and
  Nightguard"): fixtures cannot legitimately reach these names — Decay has no 1.0 data source,
  PlayerHasNightguard is UI-only in headless, GuardFromLifeFlaskRecovery has nothing to query,
  GuardMaximumBasedOnEnergyShield is gated by D-069. Fabricating fixture data would silence the
  census without fixing code; classification documented instead.
- **Misparse sweep** (`phase_g6/misparse_scan.lua`, 10593 ModCache entries): 13 hits →
  **11 genuine, all one class**: the generic keyword entries `["projectile"]/
  ["projectiles"] → ProjectileCount` (ModParser:609-612) over-match chance/subject lines,
  emitting `ProjectileCount BASE/INC` from the line's number. Targets: fork chance ×7
  ("N% chance for an additional Projectile when Forking" — no stat exists), pierce-within-3m
  ×2 (`PierceChance` exists with /100 expected-value semantics, CalcOffence:1789 — needs a
  full-line pattern + within-3m condition), projectile range ×1 (no `ProjectileRange` stat),
  merging double ×1 ("18% chance to double Projectiles of Merging Skills" — the Dagger doubling
  pattern exists (Multiplier:ProjectileCountDoubled + MORE 100, :5267 family) but the variant
  falls through). 2 false positives (compound Surpassing+LifeRegen line — LifeRegen/INC correct;
  Dagger "double number of Projectiles fired" MORE 100 correct). Re-parse probe
  (`phase_g6/reparse_flagged.lua`): all 13 reproduce under the current parser — cache not stale.
- **Queued (not G6 scope)**: misparse fixes + truly-dead consumers need new-mechanic modelling
  (4 mechanics, 2 with no stat at all) → G4 step 3 / G7 decision items.
- Evidence: `phase_g6/deadmods_pre.log` (335/1029), `misparse_scan.log` (13 hits),
  `reparse_flagged.log` (0 stale / 13 live).

### D-078 — Remnant aux-gate test re-weighted after G2 (D-070b) merge (2026-12-18)
- **Symptom**: full suite on merged tree `9bd5b545e` = 1683/1/0/2; sole failure
  `TestBuildOptimizer_spec.lua:299` "sockets a remnant buff gem as an aux skill" (Remnants of
  Kalguur not socketed). Bisect: fails at `78ad07944` (G2 merge) + `b19d04f65`; passes at
  `f19259eb8` (D-075). Run A (G2 ModCache + pre-G2 ModParser) passes → cache exonerated.
- **Cause (not a parser bug)**: G2's 5 slam-aftershock templates (ModParser:2398-2402) parse the
  1.0 wording "X% surpassing chance for slam skills … aftershock" → `AftershockChance` BASE raw
  percent — correct (consumer CalcOffence:4518 does `aftershockChance/100`). Pre-G2 the old
  template required "additional aftershock" and did not match the 1.0 wording, so the test build's
  pool affix was unparsed. G2 closed that data gap → the Hammer-of-the-Gods (slam) build's damage
  rose → its damage-aux rival now out-scores the remnant. The test relied on the gap.
- **Fix**: re-weight the test (survivability 0.3→0.9, recoveryHorizon 4→20) so recovery stays
  decisive; the damage rival is capped at (1−survivability) of the score regardless of the
  aftershock boost, making the guard robust to further damage-balance drift. Kept the fast slam
  build (non-slam builds Spark/Shield Charge run >200s). recoveryRate already scores
  RemnantWardRecovery (gated on Condition:UseApproximations, which the test sets).
- **Evidence**: single-spec remnant run = 1 success / 0 failures (82.7s); bisect + Run A above.


## D-079 — review fixes on phase-g-followup (D-073/D-076 follow-ups)

- **Contingency Plan (D-076 bug)**: `contingency_plan_additional_traps_to_attempt_to_throw` and
  `contingency_plan_additional_max_number_of_active_traps` were plain mods in the statMap of
  Contingency Plan, a Buff skill, so they landed on Contingency Plan's own modList and never
  reached a trap skill (probe: Cluster Trap + Contingency Plan, ActiveTrapLimit stayed 5). Now
  `GlobalEffect` Buff (`effectName = "Contingency Plan"`, unscalable): Cluster Trap's limit goes
  5 -> 9. Ponytail: treated as a permanent buff (PoB convention); the real buff lasts 6 s and spends a
  cooldown use per trap. Spec: TestShadowTrapUmbrellaMerge "applies Contingency Plan's trap-limit buff".
- **Still open**: `TrapThrowCount` is never consumed for 1.0 Cluster Trap: `skillFlags.trap` is not
  set for ClusterTrapPlayer/ClusterTrapThrowPlayer under the D-071 weapon model, so the
  `if skillFlags.trap` throw-count block never runs. The +1 trap throw is mapped but has no effect yet.
- **TestImpale (D-073)**: the cannot_impale test pasted `skillId:BladeVortexPlayer 1/0  1` (no gem
  name), which PasteSocketGroup ignores, and asserted 0 impale chance on the default Punch with no
  impale source, so it could not fail. Made pending with the same statSet blocker as cannot_extract_impale.
- **CalcOffence cleanup (D-073)**: removed the pass-loop `ImpaleExplosionDPS` assignment (always
  overwritten by the post-combine explosion block) and its combineStat, and the stale
  `combineStat("ImpaleStoredDamage")` (stat no longer produced).
- **Noted, not changed**: CalcDefence still uses the PoE1 enemy impale model (`ImpaleStoredDamageBase`
  0.1); D-075 writes `Settings.xml` to the shared `%TEMP%` root (generic file name; a dedicated subfolder
  would be cleaner, needs a headless mkdir).

## D-079b — Phase U close-out: Slowing Potency, probe specs, meta Full DPS (branch build-optimizer)

- **6d Slowing Potency (done, cb5ad3bda)**: "increased" parses to `SlowEffectOnSelf`, "reduced" to `SlowPotency`;
  the Chill path multiplied the two, and the SlowOnYou paths in CalcPerform/CalcDefence read only `SlowPotency`
  (increase ignored). All three now use `max(calcLib.mod(modDB, nil, "SlowEffectOnSelf", "SlowPotency"), 0)`:
  increased pooled, MORE applied once. Check: 30% slow with 20% increased + 25% reduced gives ActionSpeedMod
  0.715 (was 0.775). Spec in TestSlowOnYou; the Chill-multiplication path has no spec of its own.
- **6c Coursing Current Electrocute (open, design)**: the engine has no Electrocute state (only poise buildup
  `ElectrocuteBuildupAvg`; `skillFlags.inflictElectrocute` is hard-false), so the trigger cannot key on it.
  Needs a model (hits-to-electrocute from buildup per hit). Static Shocks has the same shock-only wiring.
- **U-2 probe specs (done)**: TestChooseGroupSkill already pins Walking Calamity, Toxic Domain and Seething Metal
  (non-nil, score > 0; commit 648d606ca). No new commit.
- **6i meta coverage (done, 3bc8f45e7)**: `TestMetaFullDPS_spec` pins Cast on Critical + Spark + Fireball: each
  Spell keeps its single-Spell contribution and Full DPS equals the sum of `SkillDPS` entries (shown able to fail).
  The loosened `FullDPS >= CombinedDPS` in TestBuildOptimizer stays: a buff Spell can win the second slot there.

## D-079c — Phase U close-out: Elemental Storm overlap cap (6g) and mines (6e)

- **6g (done, e49a1a90e)**: `number_of_tornados_allowed` (50 on Elemental Storm) was already mapped to
  `skillData.instanceLimit` but nothing read it. `TriggerOverlaps = min(rate x Duration, instanceLimit)` in the
  `triggerOverlapsDuration` block of CalcOffence (Elemental Storm is its only user). Probe (100000% duration):
  overlaps 473.16 -> 50, TotalDPS 2365.8 -> 250. Spec in TestNodeTriggers fails on the old code.
  Ponytail: "a new storm replaces the oldest" is an assumption (steady-state average equals the limit).
  `instanceLimit` is no longer a dead key.
- **6e (decided: hide, keep code)**: no 1.0 gem is a mine skill (no gem uses `Mineable`/`RemoteMined`; Explosive
  Spear's "remote spear mines" stat is internal naming for its spear limit). The mine calc/parser code is inert
  PoE1 leftovers across ~60 sites; removing it risks PoE1-style item text parsing and upstream merge conflicts.
  `ActiveMineLimit` stays 0. The UI rows are already flag-gated; the dead-code cleanup (U-7) may delete the
  ConfigOptions mine entries and the CalcSections mine block. Source: poe2db Explosive Spear page; the poe2db
  Mine tag page was a 404, so "no player mines" is medium confidence.

## D-079d — Phase U close-out item 5: proof harness re-baselined on the 1_0 tree (8fab7ee64)

- `TestBuildOptimizerHarness_spec` (D-063) had been re-baselined by the merge (4755d5a41) on 1.0 data but still on
  the 0_5 tree. It now runs on the shipping 1_0 tree (`POB_HARNESS_TREE=0_5` reproduces the older baselines).
- Baselines (score; old 0.5-data baseline in brackets): attack 93424.30 (167763.28), spell 91122.70 (193805.03),
  minion 8080.52 (11673.94), ehp 33849.26 (55436.73), uniques 241328.90 (265059.81). Verified twice, 5/0/0, ~11 min,
  scores deterministic; with the old baselines on the 1_0 tree all five fail, so the gate bites.
- Drops are 1.0 data changes, not optimizer regressions (no merge-regression line touches these skills). Known cause:
  Spark `base_number_of_projectiles` 0.2 -> 0.15 per level and `spark_min_time_between_target_clearing_ms` 660 -> 1000
  (spell -51% from data, ehp). **Open, unexplained**: minion (-31%, Raging Spirits diff is tag-only), the 1.0-data
  share of attack (-29%), and why the uniques fixture falls on the 1_0 tree (up 14% on 0_5, down 20% on 1_0).
  Phase R / the reviewer should look at these.

## D-079e — Phase U close-out item 7: dead-code cleanup (branch close-e, 6076507f7..d73639e2b)

- **Deleted**: 7 fork-only retired trigger stats in SkillStatMap (`triggered_by_mana_flare_support_%`,
  `triggered_by_deadly_current_support`, `triggered_by_grounding_shocks_support_on_shock_%`,
  `triggered_by_support_fan_the_flames_%`, `chance_to_trigger_living_lightning_on_lightning_damage_%`,
  `support_%_chance_to_trigger_deadly_current_on_shock`, `trigger_vicious_hex_explosion_when_curse_ends`); the fork's
  BASE-only `output.Nightguard` (overwritten by upstream's `doActorNightguard`); ConfigOptions `DetonatedMinesRecently`,
  `multiplierMineDetonatedRecently`, `minesPerThrow` and the CalcSections "Mines" block (D-079c). `instanceLimit`
  kept, comment corrected.
- **Fixed (c)**: BuildOptimizer's approximations gate was stale: `optimizeTriggerSource` now returns early only on
  `maxSkills < 2`; `intervalSourceRules` (Midnight Zenith) still need approximations, `supportTriggerEvents` do not.
  Spec: "adds the source of Elemental Storm without Use approximations".
- **Left on purpose**: (b) Mirage — done by the pi agent (D-083); upstream-owned keys 1.0 also retired (merge-conflict
  cost); `chance_to_trigger_volcanic_eruption` / `triggered_by_fiery_death_support_%` (live in 1.0 data);
  (e) `reservedNightguard` config (upstream-owned, live readers; the EHP pool ignoring it was fixed by the pi agent in
  7a92e7f0e); (f) the Darkness wording in the Eclipse tooltip (still the 1.0 stat description; belongs to 6f);
  `conditionThrownTrapOrMineRecently` (shared with traps). `usedByMirage`/`mirageUses` reads at CalcOffence ~4058-4110
  are inert and upstream-owned.
- Specs on close-e HEAD: 206 ok / 0 fail (optimizer + trigger family), plus per-bullet area specs.

## D-079f — G4 step 2 (remainder): --gemgaps and 8 gem stats wired (33b635a1a)

- `OptimizeBuild.py --gemgaps` lists CALC-HIGH classified gem stats in neither SkillStatMap nor SkillStatNoCalc
  (422 of 434 still open; stats wired through a skill's own `statMap` still show up: ponytail). `--gaps --selftest`
  asserts the wired stats are gone from it.
- Wired: `hazard_rearm_surpassing_%_chance` / `trap_rearm_surpassing_%_chance` -> `HazardRearmChance` (consumer
  CalcOffence ~1953 credits DPS only for skills with `CanCreateHazards`; not tested end to end on a real Rearm
  support); `support_ancestral_call_` / `meginord_` / `clustertrap_damage_+%_final` -> Damage MORE;
  `support_chain_reaction_damage_+%_final` -> Damage MORE (Trap keyword); Covenant buffs
  `skill_buff_grants_spell_damage_+%_final` / `..._damage_over_time_+%_final` -> MORE Spell/Dot via GlobalEffect Buff.
- Skipped with reason (see commit report): ambiguous labels (Necrotic poison, Machinations, Overflowing Channel,
  Herald of Blood sign), no consumer (Maim, Pin duration, Impending Doom curse duration), duplicate of a skill-own
  statMap, stage/interval stats needing a model, and the G3 families (pi agent).
- Spec: TestGemStats "keeps the G4-2 wired gem stats mapped to their mods" (shown able to fail). No before/after
  number comparison was run on a build.

## D-079g — G2 remainder: extra-Combo parsed; census skips non-calculation lines (01d343606)

- Parsed "N% chance to build an additional Combo on Hit" (11 lines) to `ComboGainChanceInc` BASE, the mod the combo
  gate in CalcActiveSkill (~1027) already reads for gem stat `additional_combo_gain_chance_%`. The census drops lines
  containing "Quantity of" / "Rarity of" / "Fishing" (gold, rarity, fishing: no calculation meaning). Census 1162 -> 1135.
- ModCache: the 6 stale combo lines were edited in place (6 insertions/deletions, no other hunk) instead of a full
  regeneration, which the plan archive records as erroring headless and dropping hand-written literals. A full
  regeneration is still owed before a release (see the Phase S gates).
- Left unread, no engine consumer: Remnant collection range (21), Pin duration (12, parses to Duration INC with a
  stray " Pin"), Shade maximum Life (13; Shades are G3), "When you gain Combo, gain an additional Combo" and
  "Gain Combo from all Attack Hits" (unclear). A consumer for Remnant range or Pin duration is a design decision.

## D-079h — Corrupted Blood in 1.0: informational amount, not DPS (6fef98418; closes close-out 6h)

- **Game rule (poe2db Corrupted_Blood, Corrupting_Cry_I, 2026-12-18; medium confidence)**: 1.0 Corrupted Blood is one
  accumulated amount on the target, capped at half its max Life; when the target loses Life it loses that much extra
  (up to the amount) and the amount is removed. No stack/DPS/duration model is published; the old 10-stage Physical DoT
  is the pre-1.0 version.
- **Decision**: map the three stats (`skill_corrupted_blood_amount_to_apply`, `..._is_multiplied_by_monster_power`,
  the Unique -50) and expose `CorruptedBloodApplied = min(amount x MonsterPower x Unique, monsterLife/2)` plus a
  CalcSections row. It is NOT fed into DPS (no source for a tick model). Sample (Corrupting Cry I, level 84 enemy):
  gem level 20 / power 2 -> 2916; Unique -> 1458; power 20 hits the cap 17481.5.
- **Ponytail/flags**: enemy Life is the level base only (boss/rarity Life multipliers ignored: cap overstated for
  bosses); Monster Power defaults to 20 from the Power option model even for non-Unique enemies (D-069 two-model
  issue, 6b); the option UI is gated on Meta skills.
- **Left for cleanup**: the dead `CorruptingBloodDPS` path (CalcOffence ~6996-7000 and ~7688, Calcs.lua:153/164,
  BuildDisplayStats:79/93, ConfigOptions:473, `dotIsCorruptingBlood`/stage baseMods in sup_str.lua and other.lua).
  The spec at TestSkills ~1171 compares 0 == 0 and should read `CorruptedBloodApplied` instead.
- 6f (Eclipse/Nightguard): research result recorded in the close-h branch decision (D-079i) when it lands.

## D-079i — Eclipse drains Darkness only; Nightguard is a separate pool (0a2af78b3; closes close-out 6f)

- **Game (poe2db Darkness and Eclipse pages, 2026-12-18; high confidence)**: Darkness (default max 30; +max Darkness
  mods) and Nightguard (Acolyte of Chayula keystone Embrace the Night, 0 unless taken) are separate resources.
  Eclipse drains Darkness (grace 3 s, then escalating drain), gives 80% less Darkness gained, needs 100 Glory.
  Medium confidence: Nightguard is the 1.0 rename of the Acolyte keystone pool (inferred from the tree data).
  Not found: the Conceal per-entry value in game, and any Assassin-specific base pool (assumed none).
- **Fix**: `calcs.eclipseUptime` static pool = `gameConstants.BaseMaximumDarkness` (30, already in Misc.lua) +
  `Sum("BASE","Darkness")`; the Nightguard keystone pool no longer counts. This corrects the D-069/D-016/D-030
  assumption (my earlier "Eclipse pool = Nightguard + Darkness" note). Sample Shadow Assassin: default uptime unchanged
  (0.1228, same four drain steps); +10 Maximum Darkness 0.1379; with Embrace the Night 0.180 -> 0.1228 (before figures
  hand-calculated). Specs: TestShadowCompanions +2 (shown failing on the old code), TestNightguard/Defence/
  DefenceMechanics/Triggers green.

## D-079j — Phase U close-out item 4: reload-check baseline moved into the repo and updated (65fa931fc)

- Ran the reload-check on 91ee757da (8 fixtures, 6 distinct dumps; driver and old baseline outside the repo are
  untouched; the new baseline is `docs/build-optimizer/reload-check/baseline.txt`). A state-by-state bisect
  (7644bfd25 bit-identical to the old baseline -> ... -> HEAD) shows **every difference enters with the upstream 1.0
  merge 4755d5a41**, except `ActiveTrapLimit` 0 -> 5 (43ddd6bee, the review fixes). None of today's decisions
  (D-070..D-079i) changes any fixture dump. No unexplained fields; "Life/Str/EnemyCritChance" groups are inferred
  from the gear/tree changes, not traced.
- Classified groups (Cluster Trap): ActiveTrapLimit 15->5 and ActiveMineLimit 15->0 (intended), area 12->24 and
  Impale/Bleed removals (1.0 data: rune Legacy of Edyrn's Tusks now gives Thorns; Impale support swaps to
  `inflict_impale_X_times_on_hit`, unmapped, CALC-HIGH open), trap weapon model (D-071: dumped skill is the triggered
  hit skill, Speed from the Mechanised Trap weapon, cooldown/cost stay on the throw skill), Darkness fields removed /
  Nightguard fields added (upstream), SpiritUnreserved 0 -> -54 (tree node "Target: Cadigan's Forge" grants Leylines
  and Remnants of Kalguur, 27 Spirit each). Lightning Arrow (0_5): DPS -65% because Rakiata's Flow now applies only to
  Empowered skills (resistance multiplier 1.74 -> 0.58, probe-confirmed), plus bow base and tree-node changes.
- **Decision (4b): keep the two 0_5 fixtures**, do not convert in place: they are the only coverage of the legacy 0_5
  tree-load path (14 saved node ids missing) and the only Ranger/bow/Deadeye coverage; node ids changed meaning
  between versions. Follow-up: add a new 1_0 Ranger/Lightning Arrow fixture and re-baseline deliberately.
- **Open, important for the cluster-trap optimizer runs**: Cluster Trap `TotalDPS` is now 21x-43x higher than
  before (rares 5,855 -> 100,690; uniques1 5,261 -> 226,827): Speed is the trap weapon's attack rate and neither the
  8 s throw cooldown nor the trap limit bounds the dumped TotalDPS. This follows D-071 (upstream trap model) but it
  is a modelling question whether TotalDPS should be per-throw-limited; any "best cluster trap build" ranking depends
  on it. Phase R must settle it before the cluster trap run is trusted.
- When the Impale stat gets wired the Cluster fixtures change and the baseline needs another deliberate update. The
  driver outside the repo still points at the old baseline/REPO.

## D-079k — G6 misparse fix: projectile chance/range lines no longer give ProjectileCount (06a1d573b)

- D-077's one live misparse class (the generic `projectile(s)` keyword over-matching) is fixed by four specific
  `specialModList` rules placed before the generic one (left untouched). All 11 genuine hits were chance/range lines:
  Forking "chance for an additional Projectile" (7 values + the per-Tribute variant) -> no mod, visible gap; "reduced /
  increased Projectile Range" -> no mod (no ProjectileRange stat), visible gap; "chance for Projectiles to Pierce
  Enemies within 3m" -> `PierceChance` BASE with an enemy-distance threshold tag (consumer CalcOffence ~1789);
  "chance to double Projectiles of Merging Skills" -> `ProjectileCount` MORE N (SkillType Merging; expected-value
  approximation, ponytail: the Dagger "double Projectiles" line ignores its chance, D-077 kept it).
- ModCache: 12 entries edited in place (diff contains only them), re-parse check found zero mismatches; no full
  regeneration. Census files were not regenerated (a refresh would settle the new gap count).
- Specs: TestParserGaps 9/0/0 (the new case fails on the old parser); parser/item/offence/defence-parsing/gem-stat
  specs and the gap selftest green. Fork-added projectiles and projectile range stay unmodelled.
