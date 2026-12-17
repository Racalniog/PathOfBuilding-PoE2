# Plan: Phase 3 — missing mechanics (not-done list)

Execution charter: the repo-root `AGENTS.md` (blanket analogy directive, 2026-12-08);
decisions are recorded in `docs/phase-decisions.md`.

Created 2026-12-08, split out of `phase2-phase3-plan.md` per user direction (one plan per phase,
each listing every point not done yet). The combined plan stays as the historical record,
`calculationGapsPlan.md` as the longer historical record.

**Scope: Phase 3 only (missing mechanics).** Excluded by the standing scope direction: optimizer
perf (#5), Phase 4/5/6, the Shadow 1.0 track, and anything gated on the official 1.0 data drop.

## Where we stand (verified 2026-12-09)

- Branch `build-optimizer`, HEAD `9f8ac88cd` (D-014 increment 15), working tree clean,
  **49 commits ahead of origin — local-only, never push without the user**.
- Phase 3 items 1 (Infusion/Archon), 2 (Charges), 4 (Ailments), 6 (Thorns/ground/overkill/
  Presence), 7 (Minions/companions/totems) are **done** with specs. Items 3 (recovery in the
  survivability score) and 5 (guard/block/stun/parry) were residual-checked in the window-14
  addendum. D-014 (2026-12-08) additionally shipped: armour-break uptime approximation (inc 1),
  ES-recharge/flask-recovery/runic-ward recovery terms (inc 3/4/7/12), remnant-orb recovery (inc
  3/4), corpse lifecycle + Gorge + Cirel's (inc 8/9/10).
- **Window-18 directive (user, 2026-12-09): nothing is ever blocked.** Every remaining family
  below is implemented as a GUI-tagged approximation per the D-014 charter (`useApproximations`
  + `Approx*` options + `ponytail:` upgrade paths). The "blocked / CLOSED / dead end / do not
  build / adjudicated" wording in item bodies below is historical and **superseded** — it records
  what the engine lacked at the time, not a reason to skip.
- Verification state (D-014 inc-12 baseline, code unchanged since): full suite **1233 / 0 / 0 / 0**,
  reload-check **FAILURES 0**.
- Also done since the combined plan was first scoped: **leech/flask overflow (window 10, A10)** —
  the combined plan's §3 "overflow has no consumer identified" entry is STALE; code confirms the
  wiring (`ModParser.lua:2589-2596` five overflow flags; `BuildOptimizer.lua:314-315`
  `approxOverflowRecovery` / `OverflowRecoveryShare` gated on a life/ward flag; mana parsed but
  not scored; whole-pool-share guess ponytail'd, Phase 6 calibrates). **Guard from sacrificed
  life — static wiring done 2026-12-05** (dodge-roll rune line as a Guard MAX source,
  approximation-gated; life-flask-based Guard pattern covered by spec).
- Verification state: full suite **1203 / 0 / 0 / 0** (663.5 s), reload-check **FAILURES 0**.

## Not-done items — window-18 implementation backlog

None of these is incremental wiring, and per the window-18 directive none of them is blocked
either: each is implemented as a tagged approximation when reached (design decisions are made by
the agent on the spot and documented in `docs/phase-decisions.md` the same day). Item bodies keep
their historical adjudication text for the record of what the engine lacked; the charter overrides
the "do not build" conclusions.

### 1. Mirage Archer / Projected Mirage

CLOSED window-11 respecting the upstream disable (re-verified 2026-12-08: `CalcPerform.lua:4139`
"TURNING OFF CALC TRIGGERS AND MIRAGES FOR TIME BEING"; `calcs.mirages` has no call site — the
local triggers re-enable at :4144 does not touch it). The engine model already exists and is
complete (`CalcMirages.lua`, 422 lines); a parallel approximation would double-count on
re-enable. Revisit only when upstream re-enables or the user approves; then full suite +
reload check + output-diff review before believing any number. 1.0 data note (gated on the
official drop): renamed Projected Mirage, Reservation Efficiency 40%→20%.

### 2. Ballista totem-damage model

RE-VERIFIED 2026-12-08 (D-005, probe32 empirical): placement/limit channels exist
(`CalcOffence.lua:1986` `BallistaPlacementTime`, `:2004` `ActiveBallistaLimit`, totem life/ES/
block/armour), but the ballista's damage reaches no output. The window-7 wording ("bolt damage is
still calculated as the player's skill ... zero consumers") was imprecise; the precise picture:

- The stat IS mapped: `support_grenade_ballista_damage_+%_final` (act_str.lua:14307 statMap →
  `mod("Damage","MORE")`; constantStats −50 at :14323) lands on the supported grenade skill's
  mod list — probe32 confirmed `Damage MORE = −50` on ExplosiveGrenadePlayer with Mortar Cannon
  socketed.
- But with Mortar Cannon socketed, mainSkill = the meta (`MetaMortarCannonPlayer`), whose computed
  DPS is 0 (probe-verified: TotemLife/placement/duration outputs only). The supported grenade
  gains totem/ballista flags and is EXCLUDED from player hit calculation (`CalcOffence.lua:6787`
  skips `skillFlags.totem`); its damage is computed nowhere. The −50% mod is dangling.
- `SupportedByMortarTotem` (Global.lua:611) is a dead type — defined, never consumed.
- The optimizer FullDPS roll-up (`BuildOptimizer.lua:159-168` `addGroupTotal`/`calcFullDPS`) only
  includes a group's skills when `includeInFullDPS` is set, and even then totem fire-rate /
  placement-uptime semantics are unmodeled.

A correct model needs a totem-actor damage pipeline (placement + uptime + fire rate + damage
routing) — new architecture, and lifting the totem hit-exclusion would cascade into every totem
build. No config-share analogy shape fits (the A4/A5 precedent is a single term; this is a whole
actor). **Adjudicated blocked, documented 2026-12-04, re-confirmed 2026-12-08.**

### 3. Elemental Sundering consume

RE-ADJUDICATED 2026-12-08 (D-006, probe33 empirical): the window-7/this-morning wording ("the
per-ailment explosion is computed nowhere") was wrong. The gem carries four stat sets — Pulse
(act_dex.lua:1713, `base_deal_no_damage`, radius 50, `elemental_sundering_number_of_explosion_allowed`
= 20) plus one explosion set per element: Cold (:1771, baseMultiplier 3.5), Fire (:1839, 1.25),
Lightning (:1901, 1.4), each converting the skill's physical damage 100% to its element. The
explosion sets DO compute through the standard damage pipeline (`baseMultiplier` at
CalcOffence.lua:4267 — the Caltrops/TriggeredTrail shape): probe33 measured AverageDamage 4.62 /
1.08 / 1.27 for Cold / Fire / Lightning on a Hardwood Spear. The optimizer reaches them: every
round calls `chooseStatSet` (BuildOptimizer.lua:3940 → :3867), which, when the selected set deals
nothing (the Pulse), cycles all sets and keeps the best-scoring one — so a Sundering build is
scored as ONE explosion per pulse of the best element: a conservative floor, not zero.

The real gaps, unchanged in verdict:

- **Consume count**: up to 20 ailments consumed per pulse, one explosion each
  (`elemental_sundering_number_of_explosion_allowed` — unmapped, tracked in the active census,
  line 114). Pob2 models one explosion per pulse.
- **External ailment source**: Sundering applies no ailments itself (explosion sets carry
  `active_skill_never_freeze_shock_ignite`; the Pulse deals no damage). The ailments it consumes
  come from OTHER build skills — and the engine models ailment application only for the main
  skill's own hits (Infusion-Remnant rates at CalcPerform.lua:1610-1622 are per-main-skill;
  Freeze rate from `FreezeBuildupAvg`, Ignite/Shock from chance×`approxRateWhileUnaffected`).
  Build-wide ailment state on nearby enemies is an E2/entity-model-class gap.
- **Multi-element aggregation**: one pulse consumes Freeze+Shock+Ignite together → explosions of
  several elements at once; the engine calculates one stat set at a time.

A consume-count term built on a guessed ailment count would be a semantically-wrong approximation
(D12 addendum 2), and a config input for "ailments available" asks the user for the modeled
quantity — circular. The current floor is safe (under-values, never over-values). **Do not
partially wire; adjudicated blocked, re-confirmed 2026-12-08 with corrected reasoning.**

### 4. ES-sacrifice sibling misparse

"Sacrifice N% of maximum Life to gain that much Energy Shield when you Cast a Spell" (item line,
ModItemExclusive) still parses as SkillName "Sacrifice" + Life BASE. A per-cast
sacrifice-for-ES event channel is new architecture; **do not partially wire**. Distinct from the
gem-side cost carrier `sacrifice_%_life_on_skill_use` → `LifeCostBase` (Extraction family), which
is DONE (window D9) — that is a cost, not a gain.

RE-VERIFIED 2026-12-08 (D-007, probe34 empirical): **closed, no code change.** The shipped item
line is the RANGE `(5-15)%`, which parses to a nil mod list + whole-line extra (no Life BASE mod);
the "Life BASE" misparse exists only for concrete `10%`/`15%` forms precomputed in the generated
ModCache.lua:9196-9197, and even those are optimizer-inert (SkillName-tagged Life BASE is skipped
for the actor pool, which reads `Sum("BASE", nil, "Life")` at cfg=nil). Modeling the ES gain needs
a per-cast ES-recovery event (none exists — recovery targets are block/kill/hit/leech only) = new
architecture, same class as D-005/D-006. An experimental parser-discard was written and reverted
(doubly inert: blocked by the stale cache, doesn't match the range form). See D-007.

### 5. Spirit Vessel companion

RE-EXAMINED window-10 (A14): still blocked, and the blocker is deeper than data.
`spiritvessel.ot` exists on disk (untracked) and the exporter's `getOTStats` can read `.ot`
files, but the `.ot` carries only behaviour flags (`uses_owners_skill_gems`,
`ignore_skill_weapon_restrictions`, `no_mana_cost`) — no Life/Damage, because the Spirit Vessel's
stats and skill list derive **dynamically from the player's socketed Bear/Werewolf/Wyvern gems**.
Needs the minion/companion model (companion = minion using copies of socketed skills; semantics
sourced D12).

RE-VERIFIED 2026-12-08 (D-008): **closed, no code change.** The engine's companion model exists
(SkillType.Companion, calcMinionLifePool, companion-slot counting) but `createMinionSkills`
(CalcActiveSkill:1271) builds skill lists from a STATIC `minionSkillList`/`skillList`; SpiritVesselPlayer
has none (dynamic copies of socketed shapeshift gems) -> placeholder fallback. Missing = all new
architecture: meta-gem socket tracking (no mechanism in src), dynamic companion skill list, the
UNMAPPED `spirit_vessel_damage_+%_final_per_skill_socketed_in_meta_gem` stat (zero consumers,
grep-verified), and dynamic companion stats (.ot carries only behaviour flags). No bounded analogy:
the missing socketed-skills->companion-copy mechanism IS the feature, and a static-list analogy
would be semantically wrong (D12 addendum 2). See D-008.

### 6. Minion/ally recovery share (A11)

RE-EXAMINED window-10: confirmed blocked. The share/redirect majority (3 of 4 lines) references
the player's *dynamic* recovery rate (not known at parse time) with no player-recovery→minion
channel; minion/ally survivability is unscored, so a modelled share would be inert. The one
full-application line is an imperfect fit for `FlasksApplyToMinion` (CalcPerform:2218) — that flag
applies *all* flask effects, over-applying to non-recovery effects. Needs player/ally
recovery-share mechanics + minion survivability scoring first.

RE-VERIFIED 2026-12-08 (D-009): **closure holds, no code change.** The four share/redirect lines
are ALREADY nil-intercepted (ModParser.lua:4502-4505) — window-9 removed the live-wrong
MinionModifier{Life BASE} misparse and kept the gap flag, so the current state IS the
documented-gap state. Both blocker claims re-confirmed: (1) no player-recovery->minion share
channel (MinionModifier is a per-mod LIST, not a share of the player's dynamic recovery rate);
(2) minion survivability UNSCORED — objective survivability = Survivability(output.TotalEHP)
(BuildOptimizer.lua:285/357-359), TotalEHP = player hit pool only (CalcDefence.lua:3558), no
minion Life feeds it -> a modelled share is INERT (D12). FlasksApplyToMinion (CalcPerform:2207)
= all-flask-effects, minion-only = imperfect fit. Blocker = new architecture (D-005/D-008 class).

### 7. Player-curse duration on self (A12)

CLOSED window-11: inert wiring prohibited. The `self_curse_duration_+%` family (6+ item lines)
has zero consumers; the player-side `Condition:Cursed` is only set by the ExtraCurse
`applyToPlayer` path, and **no data source grants self-curses anywhere in src/Data**. The
condition is boolean and `Multiplier:CurseOnSelf` an integer count — neither scales with duration
(engine lesson: flags can't be scaled). Unblock = a data source granting self-curses, or a
player-curse uptime sim (Onslaught/Arcane-Surge analogue).

RE-VERIFIED 2026-12-08 (D-010): **CLOSED state holds, no code change.** Line already nil-intercepted
(ModParser.lua:4495; window-11 removed the live-wrong generic-Duration-INC fall-through, kept the
gap flag). Zero consumers re-confirmed (grep self_curse_duration/CurseDurationOnYou/DurationOnYou/
CurseDuration across src/Modules|Classes = nothing). Engine scales curse MAGNITUDE on self
(CurseEffectOnSelf CalcDefence:2120) but has NO curse-DURATION model on self; curses-on-self only
via ExtraCurse `applyToPlayer` (ModParser:4623-4626 -> CalcPerform:3602, carries level not
duration). Wiring = INERT -> D12 prohibits; real fix needs a player-curse-duration mechanic.

### 8. Ground-coverage model (A2)

CLOSED window-11: no clean analogue. The shape is an engine-design choice with no public spec;
FlaskUptimeShare is survivability-only; flag/text mods cannot be uptime-scaled (engine lesson);
the five remaining jagged carriers are documented dead-ends. The user-asserted `OnJaggedGround`
condition remains the model. Future work = a ground-sim window (kind-3: patch area + enemy
position + uptime). Blocks JaggedGroundSupport's spend conversions (Phase 2 item 3).

RE-VERIFIED 2026-12-08 (D-011): **CLOSED state holds, no code change.** No ground-sim model exists;
only ground term = Briarpatch share approx (ConfigOptions:1774, tooltip: "PoB has no ground-patch
or enemy-coverage model"). Intended stopgap in place: `OnJaggedGround` = USER-ASSERTED config
checkbox (ConfigOptions:2083-2084 -> Condition:OnJaggedGround FLAG), consumed as ActorCondition var
by jagged-ground mods (ModParser:2629/2631/814/2633). No clean analogue — real model needs a
kind-3 ground-sim window (patch area + enemy position + uptime), no public spec; flag/text mods
cannot be uptime-scaled. Future work = ground-sim window, not an analogy now.

### 9. Event-rate blockers (item 5 remainder)

Modelled now: Guard (`sharedGuardAbsorb`, largest source only), Block (chance/max/spell/
projectile/over-cap), stun threshold, Parry (config + enemy debuff), Avoid Death from Hits
(approx, capped 99), dodge roll (config condition). Remaining — no PoB event rate exists:

- Armour-break uptime model (the gain channels count every declared hit as a full break).
- Guard-from-sacrificed-life / life-flask-based Guard event rates (static wiring done — see
  "where we stand").
- Thorns on Stun + retaliation cooldowns.
- Stun / Freeze / Heavy-Stun rates as event sources (the heavy-stun charge channel reads the
  stun-buildup share as a proxy).
- Daze magnitude/duration: no channel exists — Daze is only `DazeChance` + the `Dazed` actor
  condition and is absent from the poise/magnitude ailment loop (CalcOffence.lua:5748 covers
  Freeze/Electrocute/HeavyStun/Pin).

TRIAGED 2026-12-08 (D-012); **armour-break uptime BUILT 2026-12-08 (D-014 inc 1,**
`approxArmourBreakUptime` config share, the gain channels x an uptime share**)** — the D-012
"no unbuilt bounded analogy" verdict predates the charter; under window-18 every remainder here
gets a tagged approximation when reached. The one fitting analogy (capped buildup-share proxy) is
ALREADY built — heavy-stun charge channel reads HeavyStunBuildupAvg/100 capped x hits
(CalcPerform:599-600). (1) Armour-break: gain
channels wired, gated by USER-ASSERTED `ArmourFullyBroken` toggle (CalcPerform:886-903/1070) = A2-shaped
stopgap; uptime model = built as approxArmourBreakUptime (inc 1). (2) Guard-from-life-sacrifice/flask: static wiring
DONE 2026-12-05 (Guard MAX + UseApproximations gate, ModParser:5447-5454). (3) Thorns-on-stun /
retaliation: thorns + retaliation SkillType + UsedRetaliationRecently + cooldowns modelled; on-stun
trigger event rate absent. (4) Stun/freeze/heavy-stun rates: heavy-stun proxy is the built analogue;
rest need a PoB event rate. (5) Daze magnitude/duration: chance+condition modelled; magnitude/
duration have NO channel AND no shipped data source (all shipped Daze lines are chance/condition —
grep-verified), so the latent "Daze Duration"->generic-Duration parse (ModCache:3246) is INERT;
Daze absent from buildupTypes (Data.lua:420). Common thread: event/timeline mechanics, no PoB event
rate; config-share analogues would be circular guesses (D12 addendum 2).

### 10. Offering entity survivability

DEAD END, do not re-explore: engine offerings (Bone/Pain/Soul) are modelled only as BUFFS
(`buffNotPlayer`/`buffMinions` toggles), never as damageable entities; no bone-spike HP/shield/
damage-taken/"created Recently" model exists and `bone_offering_damage_taken_+%_final` has zero
calc consumers. The "Utmost Offering" tree line (score 62.5) would require a whole new
offering-entity survivability mechanic for a number the engine computes nowhere.

RE-VERIFIED 2026-12-08 (task #18): blocker holds, no code change. Offerings still buff-only —
`SkillType.Offering` + `ActiveOfferingTypes` multiplier, treated as always-up buff skills
(CalcPerform.lua:1972-2019), never damageable entities; `bone_offering_damage_taken` has zero
calc consumers AND no parse line (grep of src/Modules|Classes|SkillStatMap); "Utmost Offering"
tree line still present (QueryMods.lua:4335 "Allocates Utmost Offering" -> GrantedPassive "utmost
offering", also TradeSiteStats.lua:9393). Conditions unchanged -> dead end stands.

### 11. Entity-model backlog (cross-reference: Phase 2 items 4/7)

Haemocrystals / Caltrops / Toads / Remnants entity shapes: the confirmed analogue is the E1
consume-event + entity-with-timer shape (shapes sourced D12; detonation timer ≈ Earthquake
aftershock delay). The same engine work unblocks both plans' families; Phase 6 calibrates entity
rates in-game. Multi-slam aggregated attack time is Phase 6 by definition (out of scope here).

SCOPED 2026-12-08 (D-013); **partly built since by D-014**: the entity-lifecycle work landed as
increments — corpse lifecycle + consume (inc 8), Gorge corpse→flask-charge (inc 9), Cirel's
per-totem (inc 10), remnant-orb recovery terms (inc 3/4), armour-break uptime (inc 1). The
config-share precedents remain: A4 Caltrops (`multiplierCaltropsTriggerShare`,
ConfigOptions:1771) + A5 Briarpatch (`multiplierBriarpatchGroundShare`, :1774), default 0,
Phase 6 calibration. Under the window-18 directive the remaining families (A6 Toads damage,
A7 Haemocrystals, remnant conditional spawns, splinter/wildshard stacks, ...) are implemented as
tagged approximations when reached — guessed rates are legitimate under the charter because every
term carries an `Approx*` GUI tag and a Phase 6 calibration path. Phase 3 stays open until the
window-18 backlog is worked through.

## Suggested window order

Per the charter (`AGENTS.md`), D-002 and the window-18 directive, the remaining items are worked
through in order as tagged approximations — decisions are made by the agent and documented in
`docs/phase-decisions.md`; the mission is to complete both phases end to end. Window-18 order:
inc 18.1 flask-uptime-from-generation keystone → 18.2 killing-blow family → 18.3 Feast of Flesh →
18.4 Bitter Dead consume-count → 18.5 charge spend-timing clock → 18.6+ the remainder (remnant
conditional spawns, warcry echo, ward/life-spend conversions, one-shots, projectile geometry,
ES sacrifice, minion recovery share, AbidingHex, thorns-on-stun, ballista, sundering consume).
Items previously marked CLOSED (1 Mirage Archer — upstream-disabled; 6 A11; 7 A12; 8 A2; 10
offering) get the same treatment when reached: implement + tag, or record a concrete structural
fact (e.g. the upstream disable) in `phase-decisions.md` — never a skip.

## Verification tooling (paths)

- Suite runner: `AIProgressFolder/PathOfBuilding-PoE2/window16/full_suite.sh` (sed the window
  number for a new window; ~11 min, writes its own log).
- Reload check: `AIProgressFolder/PathOfBuilding-PoE2/optimizer-test/reload-check/
  reload_check_driver.py`.
- Census: `AIProgressFolder/PathOfBuilding-PoE2/gem_census/run_active.py` / `run.py`.
- Lua syntax check + busted: `AIProgressFolder/PathOfBuilding-PoE2/busted-toolchain/run-spec.sh
  <spec>`.