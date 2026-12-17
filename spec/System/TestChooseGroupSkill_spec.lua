-- Reviewer probes from the Phase U review (Walking Calamity / Toxic Domain / Seething Metal), pinned as
-- specs per forwardPlan Phase U close-out item 2. Contract (0148b3572 chooseGroupSkill fix): a weapon-Attack
-- main skill is kept before the weapon step; after the weapon step a sibling that scores may win. Before the
-- fix the keep was unconditional and these returned nil. All three must optimize to a non-zero score.
describe("TestChooseGroupSkill", function()
	-- 1.0 skills; the suite default pin in TestBuildOptimizer_spec is 0_5 (see its comment).
	local origTreeVersion = rawget(_G, "latestTreeVersion")
	local optimizer

	before_each(function()
		_G.latestTreeVersion = "1_0"
		newBuild()
		optimizer = LoadModule("Modules/BuildOptimizer")
	end)

	after_each(function()
		_G.latestTreeVersion = origTreeVersion
	end)

	-- Small search space so the test stays fast (same shape as TestBuildOptimizer_spec).
	local quickOptions = {
		rounds = 1,
		points = 8,
		ascendancyPoints = 2,
		maxSupports = 2,
		supportStarts = 1,
		baseCandidates = 1,
		weaponCombos = 1,
		treeVerify = 3,
		treeRefineFails = 1,
		runes = false,
		auxSkills = false,
		flasks = false,
		weaponSets = false,
		treeWidth = 1,
	}

	local function optimize(skill, class)
		assert.is_true(optimizer.SetupCharacter(build, { class = class, skill = skill }))
		assert.is_not_nil(optimizer.Optimize(build, quickOptions))
		local output = build.calcsTab.mainOutput
		return (output.CombinedDPS or 0) + (output.Minion and output.Minion.CombinedDPS or 0)
	end

	it("Walking Calamity (Warrior) optimizes to a score", function()
		assert.is_true(optimize("Walking Calamity", "Warrior") > 0)
	end)

	it("Toxic Domain (Ranger) optimizes to a score", function()
		assert.is_true(optimize("Toxic Domain", "Ranger") > 0)
	end)

	it("Seething Metal (Warrior) optimizes to a score", function()
		assert.is_true(optimize("Seething Metal", "Warrior") > 0)
	end)
end)