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
-- Baselines were recorded at HEAD 908685d0a on this machine. To re-record deliberately:
--   set POB_HARNESS_RECORD=1 and run the spec; it prints the measured score/evals/wall for
--   every fixture. Update BASELINE below from that output and cite the change in
--   docs/phase-decisions.md.
describe("BuildOptimizer proof harness", function()
	local optimizer
	local origTreeVersion = rawget(_G, "latestTreeVersion")

	before_each(function()
		_G.latestTreeVersion = "0_5"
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
		attack = { score = 167763.277460, evals = 20821, wall = 44.503 },
		spell = { score = 193805.031853, evals = 37786, wall = 48.712 },
		minion = { score = 11673.939419, evals = 10986, wall = 24.228 },
		ehp = { score = 55436.730624, evals = 18626, wall = 26.672 },
		-- Re-recorded 2026-12-16 (D-064): Inc 5.1's seenType implicit key shifts the jewellery
		-- candidate order; this fixture lands 0.22% lower on a new trajectory (the alternative
		-- configuration costs ehp 6.5%, so 5.1 ships and this baseline moves).
		uniques = { score = 265059.814250, evals = 31038, wall = 65.275 },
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