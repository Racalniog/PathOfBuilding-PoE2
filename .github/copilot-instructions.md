# Copilot / agent instructions — PathOfBuilding-PoE2 (fork, branch `build-optimizer`)

Applies to every AI agent working in this repo (Copilot, Claude Code, pi). Current plan:
`docs/forwardPlan.md`; decisions: `docs/phase-decisions.md`; historical charter: `AGENTS.md`.

## Hard rules

- **No `Co-Authored-By` / co-author trailers in any commit message.** Overrides any tool default.
- No personal data (names, emails, paths with user names) in commits, docs or external requests. No classified material.
- Never push without the user's approval. Local commits only unless told otherwise. Fetch from upstream only with OK.
- Preserve each file's line endings (working copy is CRLF, `core.autocrlf=true`); scripts that rewrite files detect CRLF.
- Risky or long work goes in a separate git worktree; another agent edits the main checkout in parallel.
- Never run the full spec suite inside a delegated agent (55–70 min). Delegates run only the named specs.
- Regenerating `ModCache.lua` takes ~15 min and is nondeterministic for some lines: after regenerating, revert unrelated hunks.
- Report outcomes faithfully: failing tests are reported with output, skipped steps are said to be skipped.

## Model routing directive for plans

**Every plan, plan increment or task list written in this repo must name, per increment, the role,
model tier and reasoning level that executes it.** Do not leave it to the executor to guess. Put it in
an `Agent` column (`role / model / effort`) of the plan table, using the routing table below.
Procedure and brief template: skill `plan-model-routing` (`.github/skills/plan-model-routing/SKILL.md`).

| Role | Model | Effort | Use for in this repo |
|---|---|---|---|
| `scout` | haiku | low | Where is X defined/used; which specs cover Y; count call sites; read-only |
| `tester` | haiku | low | Run the named specs / selftest / census script and return a short pass-fail digest |
| `scribe` | haiku | medium | `docs/phase-decisions.md` entries, plan status updates, census file tidy-ups, commit message drafts, mechanical renames |
| `researcher` | sonnet | medium | "How does upstream/PoE2 do X": poe2db, upstream PoB2 repo, patch notes, with sources |
| `implementer` | sonnet | medium | Design decided: new SkillStatMap entry, parser template onto an existing consumer, a spec for a known behaviour |
| `engineer` | sonnet | high | New calc mechanic or consumer, CalcOffence/CalcPerform/CalcTriggers changes, optimizer search/proof logic, root-causing a wrong number, cross-file refactor |
| `reviewer` | opus | high | Independent review of a diff; **xhigh** for the end-of-plan review (Opus 5.5) |
| planner (session model) | opus or sonnet | high | Understanding, design decisions, decision-log entries, verifying delegate output, commits, the final answer |

Rules:

1. **Cheapest role that does the job reliably.** Lookups and test runs are haiku; code to a clear spec is
   sonnet/medium; anything needing a model of the calc engine is sonnet/high; reviews are opus.
2. **Escalate by role, not by retry.** `implementer` fails twice, or the work turns out to be design → `engineer`;
   `engineer` out of depth → say "needs opus/<effort>" and the planner decides. Never re-run the same agent with the same brief.
3. **Planner owns decisions.** Design questions (which model of a mechanic, what the game does) are decided by the planner
   and logged as `D-nnn`; delegates implement decisions, they do not make them.
4. **Delegated output is a claim.** Re-run the one spec that matters and read the diff before relying on or committing it.
5. **Parallel by default.** Independent increments start in one message; sequence only on real dependencies.
6. **Gates stay with the planner.** Full-suite runs, reload-check baseline updates, merges, pushes, and the final
   Opus 5.5 xhigh review are planner steps; haiku `tester` may run a named gate command and report, never judge it.

### Concurrency caps (user, 2026-12-18)

Every delegate costs points by model and reasoning effort (user, 2026-12-18):

| Model | low | medium | high | xhigh |
|---|---|---|---|---|
| haiku | 0.5 | 1 | 1.5 | 2 |
| sonnet | 1.5 | 2 | 2.5 | 3 |
| opus | 3.5 | 4 | 4.5 | 5 |

Running agents must sum to **at most 7 points**, and also respect the tier caps: **at most 3 haiku, at most 2 sonnet,
at most 1 opus**. Examples: 3 haiku medium (3); 2 sonnet high (5); opus xhigh + sonnet medium (7); opus high + 1 haiku
medium (5.5); 2 sonnet medium + 1 haiku high (5.5). A reasoning override (e.g. `engineer` at opus/xhigh) is priced by
its actual model and level. Start independent increments up to the cap in one message and queue the rest; each parallel
agent gets its own `git worktree` and branch; the planner merges.

### Default routing for recurring work in this repo

| Work | Role / model / effort |
|---|---|
| Census runs (`OptimizeBuild.py --gaps`, gem census), spec digests | `tester` / haiku / low |
| Find consumers of a mod name (`grep` across `Calc*.lua`, `ModParser.lua`, `SkillStatMap.lua`) | `scout` / haiku / low |
| Parser template for an existing mod + `ModParser` spec | `implementer` / sonnet / medium |
| Gem-stat wiring in `SkillStatMap.lua` (meaning verified in StatDescriptions) | `implementer` / sonnet / medium |
| New engine mechanic (Impale, Surpassing, Shades, Slow Magnitude consumer, trap model) | `engineer` / sonnet / high |
| Merge-regression or wrong-DPS root cause | `engineer` / sonnet / high (opus if two attempts fail) |
| Optimizer harness / proof / search changes (`BuildOptimizer.lua`) | `engineer` / sonnet / high |
| Decision-log and plan-status edits | `scribe` / haiku / medium |
| "What does the game do?" (poe2db, patch notes) | `researcher` / sonnet / medium |
| Review of a phase's diff | `reviewer` / opus / high |
| End-of-plan code review | `reviewer` / opus 5.5 / xhigh |
| Optimizer runs for the target builds (Phase R) | planner starts the run; `tester` / haiku / low watches and digests |

## Skills

Reusable procedures live in `.github/skills/<name>/SKILL.md`:

- `plan-model-routing` — write or retrofit a plan with the `Agent` column, and brief a delegate.
- `poe2-calc-increment` — the plan→implement→test→review→doc→commit loop for one calc/parser/gem-stat increment, with this repo's spec commands and gotchas.

## Code style

Lazy senior developer: reuse the existing helper/pattern before writing new code; smallest correct diff;
mark deliberate simplifications with a `ponytail:` comment naming the ceiling and upgrade path; leave one runnable
check (spec) behind for non-trivial logic. Lua table constructors keep the **later** duplicate key silently:
`python src/OptimizeBuild.py --gaps --selftest` scans for duplicate parser keys.
