# AGENTS.md — Phase 2 + Phase 3 completion charter (PathOfBuilding-PoE2)

Scope: the Phase 2 + Phase 3 completion charter below is **historical** — those phases were
reopened by the 1.0 tree/export. The current plan is `docs/forwardPlan.md` (Phase F review fixes →
G0 census → Phase U upstream 1.0 sync → Phase G gaps); the old phase plans live in
`docs/archive/`. The other tracks (optimizer perf, Phase 4/5/6 measurement, Shadow 1.0) keep their
own documents.

## Model routing

Plans name role / model / effort per increment: see `.github/copilot-instructions.md` (routing table) and the skill
`.github/skills/plan-model-routing/SKILL.md`. No co-author trailers in commits.

## Mission

The agent completes Phase 2 (gem-stat wiring) and Phase 3 (missing mechanics)
end to end, working autonomously. Completion lives in the commits, the specs,
and the docs; the user reads the current state from the decisions log and the
plan documents at any time.

## Blanket analogy directive (user, 2026-12-08)

- Every design decision an increment needs is made by the agent on the spot,
  written into `docs/phase-decisions.md` the same day, and the build proceeds
  on that decision.
- Every Phase-6-marked item gets an analogy build from a confirmed similar
  implementation: copy the pattern, adapt it, and mark the ceiling plus the
  upgrade path with a `ponytail:` comment. An approximation's semantics are an
  assumption to mark and continue with — the docs carry it forward to Phase 6
  calibration.
- When a build turns out structurally zero or semantically wrong (the A7
  Haemocrystals precedent), the agent reverts it, records the lesson in
  `docs/phase-decisions.md`, and continues with the next increment.

## Keep-going rule

- The working order is the registered task list (task-driver state in
  `AIProgressFolder/PathOfBuilding-PoE2/task-driver/state.json`); each task
  finishes as **done** carrying its evidence: commit sha + spec result + check
  output.
- Progress stays visible in the docs at all times: decisions, ceilings, and
  reversions are written down as they happen, so every session — including one
  opened from a handoff — picks up mid-flow.
- A session's natural end is an empty task list, every item carrying evidence.

## Scope facts

- The branch `build-optimizer` stays local; origin publishing is an action the
  user takes. Commits group logically with descriptive messages.
- In-game calibration (Phase 6) is a separate track measured on real hardware;
  this charter builds the models, specs, and docs that calibration reads.
- The 1.0-data-gated items live on the Shadow 1.0 track; this charter covers
  the plans on current data.

## Standing engineering rules

- **Check upstream first (user directive, 2026-12-13):** before implementing any
  feature or mechanic, fetch `upstream`
  (PathOfBuildingCommunity/PathOfBuilding-PoE2) and check whether it is already
  implemented there. An existing upstream implementation beats writing new code —
  port or merge it (this is the reuse rung of the lazy-senior ladder applied to the
  parent project). Record the upstream commit/PR the port came from in the decisions
  log entry. Upstream is read-only for this repo: never push to it, and local-only
  systems (optimizer, Shadow 1.0 data, converter) stay out of upstream-bound diffs.
- The verify triple ships with every increment: spec suite green;
  `reload_check_driver.py` bit-identical (FAILURES 0); census delta exactly
  equals the stats touched.
- An implementation counts as done when a minimal optimizer run reaches the
  wiring path.
- Line endings are mixed per file — preserve each file's own endings; assert
  anchors match exactly once.
- Stats referenced by a `ponytail:` comment stay out of `SkillStatNoCalc.lua`.
- Probe files inside the repo are deleted before committing; working artifacts
  live in `AIProgressFolder/PathOfBuilding-PoE2/<window>/`.
- Verification tooling paths are listed in the "Verification tooling" section
  of each phase plan.