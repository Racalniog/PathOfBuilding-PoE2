# The approximation model (live reference)

Moved here 2026-12-17 from [archive/calculationGapsPlan.md](archive/calculationGapsPlan.md)
(frozen history) because shipped code cites it as the design for the shipped Approximations
toggle: [ConfigOptions.lua:111](../src/Modules/ConfigOptions.lua), [CalcTools.lua:60](../src/Modules/CalcTools.lua).
Design decisions: D-016 (share approximation, fork pending), D-054/D-055 (NoCalc flags).

## The approximation model

For effects that depend on events, PoB calculates an **expected value** from a few
playstyle assumptions, instead of ignoring the effect or assuming it's always on.

**Inputs.** New configuration options with sensible defaults per scenario (boss / mapping):

- hits per second: from the calculation itself
- kills per second: a scenario default, editable
- enemies in Presence / nearby: a scenario default
- dodge rolls, skill uses and damage taken per second: from the calculation or a default

**Rules.** One small set of shared functions, not one approximation per modifier:

| Effect type | Expected value |
|---|---|
| Buff for D seconds with chance p per event, event rate r | uptime = 1 − e^(−p·r·D) |
| Stacking buff, max N stacks, each lasting D | average stacks ≈ min(N, p·r·D) |
| "Every T seconds, gain X" | rate 1/T. With a duration D: uptime min(1, D/T) |
| "Recover X on kill / on event" | X · p · r per second, added to recovery |
| Charge gain p per event, decay D, max N | average charges ≈ min(N, p·r·D) |
| Cooldown-limited trigger | rate = min(event rate · p, 1 / cooldown) |

**Visibility.**
- Approximations are **off by default**. They're turned on with the *Approx* button in the sidebar
  or *Use approximations* in the Configuration tab, and both stay in sync.
- Each approximated modifier gets a flag. The calcs breakdown shows these values as
  approximations ("≈").
- A configuration switch turns all approximations off, so you can compare exact and approximate
  results.
- The optimizer reports how much of a build's score comes from approximations. A build that
  depends on them shows that in its summary.

**Calibration.** The defaults for kills and enemies per second are guesses at first. Phase 6
measurements replace them. Mark them in the code with a `ponytail:` comment naming the
assumption, so they can be upgraded later.
