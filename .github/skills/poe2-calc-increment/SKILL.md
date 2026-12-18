---
name: poe2-calc-increment
description: Use for one calc, parser or gem-stat increment in this PoB2 fork: plan, implement, test with the right specs, review, document in the decision log, commit. Contains the repo's commands, spec map and gotchas.
---

# One calc / parser / gem-stat increment

1. **Understand** the mod's path: `ModParser.lua` (text → mod) → `ModCache.lua` (generated) → consumer in
   `CalcOffence` / `CalcPerform` / `CalcDefence` / `CalcTriggers` / `CalcSetup`. Gem stats: `SkillStatMap.lua`
   (or `SkillStatNoCalc.lua` when cosmetic). Find the consumer first: `grep -n "<ModName>" src/Modules/*.lua`.
   A mod nothing reads is a **dead mod** (G6): do not add a parse without a consumer unless it is logged as parse-only.
2. **Decide** the semantics from the game (poe2db / StatDescriptions text). Pick the most accurate model; when unsure,
   write the assumption into `docs/phase-decisions.md` (`D-nnn`) and mark the shortcut with `ponytail:`.
3. **Implement** the smallest change. Gem stat on a Buff skill must be wrapped in
   `{ type = "GlobalEffect", effectType = "Buff", effectName = "<Skill>" }`, otherwise it lands on the buff skill's own
   modList and never reaches the damage skill (D-079 precedent). Verify with a probe: output before/after.
4. **Spec** in `spec/System/Test<Area>_spec.lua`. Socket groups use the gem **name**, e.g.
   `build.skillsTab:PasteSocketGroup("Cluster Trap 20/20  1")`; `skillId:Foo 1/0  1` without a name is silently ignored,
   so a test using it cannot fail. A new assertion must be able to fail: check it fails on the old behaviour.
5. **Run only the relevant specs**: `bash <scratch>/run-spec-*.sh spec/System/<File>_spec.lua ...` (repo-relative paths).
   Typical set: `TestParserOther`, `TestParserGaps`, `TestOffence`, `TestTriggers`, `TestSkills`, `TestGemStats`, plus the
   spec for the area. Parser change: also `python src/OptimizeBuild.py --gaps --selftest` (must print `selftest ok`).
   Changing `ModParser.lua` needs a `ModCache.lua` regeneration (`REGENERATE_MOD_CACHE=1`, ~15 min); revert unrelated hunks.
6. **Review**: re-read the diff for duplicate Lua table keys (later one wins silently), line endings (CRLF), consumers of renamed outputs
   (`grep` every use of an output name you removed), dead assignments overwritten later.
7. **Document**: `D-nnn` entry in `docs/phase-decisions.md` (what, why, evidence, open items) and the status in `docs/forwardPlan.md`.
8. **Commit**: small, logical, descriptive message, **no co-author trailer**. Do not push without user approval.
9. **Gate (planner only)**: full suite (55–70 min, run in the background, never in a delegate), reload-check baseline, proof harness.
