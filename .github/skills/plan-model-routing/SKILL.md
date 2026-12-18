---
name: plan-model-routing
description: Use when writing, extending or retrofitting a plan, increment list or task table in this repo (docs/forwardPlan.md style), and when delegating an increment to a sub-agent. Assigns role, model tier and reasoning effort to every increment and produces the delegate brief.
---

# Plan model routing

Source of truth for roles/models/effort: the routing table in `.github/copilot-instructions.md`.

## Writing a plan

1. Split work into **small, independently verifiable increments** (one behaviour, one spec, one commit).
2. For every increment add an `Agent` cell: `role / model / effort`, picked from the table by what the work *is*:
   - finding or counting → `scout / haiku / low`
   - running named specs, selftest, census → `tester / haiku / low`
   - docs, decision-log, status → `scribe / haiku / medium`
   - upstream or game-rule research → `researcher / sonnet / medium`
   - design decided, files named → `implementer / sonnet / medium`
   - new mechanic, calc consumer, optimizer logic, root-causing → `engineer / sonnet / high`
   - review → `reviewer / opus / high`; end of plan → `reviewer / opus 5.5 / xhigh`
3. Mark **planner-only** increments (design decisions, `D-nnn` entries, merges, pushes, full-suite gate,
   reload-check baseline update) as `planner`.
4. Mark which increments are **independent** (start in one message) and which depend on another's output.
5. Each increment states its **check**: the spec file(s) to run, or the command whose output proves it.
6. If an increment's design is still open, split it: a `planner` decision step, then an `implementer` step.

Plan row template:

| # | Increment | Files | Check | Agent |
|---|---|---|---|---|
| X1 | one-line behaviour | `src/Modules/...` | `spec/System/TestX_spec.lua` | `implementer / sonnet / medium` |

## Concurrency caps

At most 3 haiku or 2 sonnet at once (haiku = 1 point, sonnet = 1.5, budget 3) and at most one opus at a time.
Each parallel agent gets its own worktree and branch. If a plan wave has more increments than the cap, split it into waves.

## Retrofitting an existing plan

Add the `Agent` column to each phase table; do not rewrite the plan's content. Default by the
"Default routing for recurring work" table. Log the change as a one-line note in `docs/phase-decisions.md`.

## Briefing a delegate (the brief is all it knows)

State: goal and why; the worktree and branch; exact files; the check command; constraints
(no co-author trailers, no push, preserve CRLF, no full suite, no personal data); what is already ruled out;
the **shape of the answer** (commit shas, spec ok/fail counts, wired vs skipped with reasons).
Point at files instead of pasting them. One increment per agent. Give a reviewer the diff, not your conclusion.

## After the delegate returns

Re-run the one spec that matters, read the diff, confirm "done" matches the brief, then commit.
If it failed or skipped something, say so. Escalate by role (implementer → engineer → planner/opus), never retry identically.
If the agent reports that a tool was denied, do not work around it: ask the user for the permission.
