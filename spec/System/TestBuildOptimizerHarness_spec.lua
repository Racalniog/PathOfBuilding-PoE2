-- Multi-fixture proof harness for the build optimizer (Increment 5.0, D-060 option a).
--
-- Every Phase 5 search-quality change (5.1-5.4) must keep every fixture at or above its
-- recorded baseline score, within a generous eval/wall-clock ceiling, or it must update the
-- baselines here deliberately with a phase-decisions.md entry. The fixtures cover the paths the
-- Phase 5 increments touch:
--   attack  - weapon-restricted attack (rankBases weapon path, craftAffixes)
--   spell   - caster + restarts>1 (restart diversity, Optimize multi-run ranking)
--   minion  - minion DPS metric + spirit/gem requirements
--   ehp     - survivability/recovery scoring branch
--   uniques - allowUniques + baseCandidates > 1 (unique pairing, base diversity; avoids the
--             D-060 baseCandidates = 1 no-op)
--
-- Baselines were first recorded at HEAD 908685d0a and re-recorded for 1.0 data (see BASELINE). To re-record deliberately:
--   set POB_HARNESS_RECORD=1 and run the spec; it prints the measured score/evals/wall for
--   every fixture. Update BASELINE below from that output and cite the change in
--   docs/phase-decisions.md.
local TREE = os.getenv("POB_HARNESS_TREE") or "1_0" -- 0_5 only for comparing against the pre-1.0 tree; baselines are for 1_0
describe("BuildOptimizer proof harness", function()
	local optimizer
	local origTreeVersion = rawget(_G, "latestTreeVersion")

	before_each(function()
		_G.latestTreeVersion = TREE
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
	end)

	after_each(function()
		_G.latestTreeVersion = origTreeVersion
	end)

	-- Small search space so the harness stays fast; baseCandidates > 1 so 5.1's rankBases
	-- diversity actually runs, treeWidth 1 so tree search stays single-variant.
	local harnessOptions = {
		rounds = 2,
		points = 40,
		ascendancyPoints = 2,
		maxSupports = 2,
		supportStarts = 1,
		baseCandidates = 2,
		weaponCombos = 1,
		combos = false,
		runes = false,
		auxSkills = false,
		flasks = false,
		weaponSets = false,
		uniquePairAnchors = 1,
		treeVerify = 3,
		treeRefineFails = 1,
		treeWidth = 1,
	}

	-- Recorded at HEAD 908685d0a. score: optimizer result; evals: ctx.evals; wall: os.clock CPU
	-- seconds of the Optimize call. Ceilings are deliberately loose (the score/evals are the
	-- real gate; wall only catches runtime blow-ups across machines).
	local BASELINE = {
		-- Re-recorded 2026-12-18 (U-5): the fixtures now run on the shipping 1_0 passive tree (TREE below) with 1.0 data,
		-- measured at cd6abb3c8 on this machine, deterministic score. Earlier baselines: 0.5 data (D-063/D-064: attack
		-- 167763, spell 193805, minion 11674, ehp 55437, uniques 265060) and 1.0 data on the 0_5 tree (4755d5a41: attack
		-- 118806, spell 95038, minion 8323, ehp 35318, uniques 302954; still reproducible with POB_HARNESS_TREE=0_5).
		-- wall was measured with two harness runs sharing the CPU, so it is a loose ceiling.
		attack = { score = 93424.296851, evals = 22702, wall = 70.743 },
		spell = { score = 91122.704794, evals = 58846, wall = 218.490 },
		minion = { score = 8080.516813, evals = 21054, wall = 125.609 },
		ehp = { score = 33849.259747, evals = 29937, wall = 84.148 },
		uniques = { score = 241328.904661, evals = 33572, wall = 81.949 },
	}

	local fixtures = {
		{ name = "attack", class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow", level = 80, options = { } },
		{ name = "spell", class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark", level = 80, options = { restarts = 2 } },
		{ name = "minion", class = "Sorceress", skill = "Raging Spirits", level = 60, options = { points = 30, ascendancyPoints = 0 } },
		{ name = "ehp", class = "Sorceress", ascendancy = "Stormweaver", skill = "Spark", level = 80, options = { survivability = 0.5, recoveryHorizon = 4 } },
		{ name = "uniques", class = "Ranger", ascendancy = "Deadeye", skill = "Lightning Arrow", level = 80, options = { allowUniques = true } },
	}

	local record = os.getenv("POB_HARNESS_RECORD") == "1"

	for _, fixture in ipairs(fixtures) do
		it("keeps the " .. fixture.name .. " fixture at or above its baseline", function()
			local ok, errMsg = optimizer.SetupCharacter(build, {
				class = fixture.class, ascendancy = fixture.ascendancy, skill = fixture.skill, level = fixture.level,
			})
			assert.is_true(ok, errMsg)

			local options = { }
			for key, value in pairs(harnessOptions) do
				options[key] = value
			end
			for key, value in pairs(fixture.options) do
				options[key] = value
			end

			local before = os.clock()
			local result, optErr = optimizer.Optimize(build, options)
			local wall = os.clock() - before
			assert.is_nil(optErr)
			assert.is_truthy(result)
			assert.are.equals(0, result.errors)

			if record then
				print(string.format("HARNESS %s score=%.6f evals=%d wall=%.3f", fixture.name, result.score, result.evals, wall))
			end

			local base = BASELINE[fixture.name]
			assert.is_true(result.score >= base.score * (1 - 1e-6),
				string.format("%s score regressed: %.6f < baseline %.6f", fixture.name, result.score, base.score))
			assert.is_true(result.evals <= base.evals * 3 + 50,
				string.format("%s eval count blew up: %d > baseline %d", fixture.name, result.evals, base.evals))
			assert.is_true(wall <= base.wall * 5 + 30,
				string.format("%s wall time blew up: %.1fs > baseline %.1fs", fixture.name, wall, base.wall))
		end)
	end
end)