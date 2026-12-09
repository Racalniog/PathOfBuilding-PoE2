-- Bitter Dead corpse-consume core count (D-014 inc 18.4). The gem spends Ward to transform
-- Corpses into bitter cores; each core beyond the first adds +100% MORE Damage. The corpse
-- block models the supply as a per-use flow: cores per use = kills/s / cast rate, clamped to
-- the gem's consume count N (a gem-level stat). Below one core the build takes no penalty.
-- The gem is a normal active gem (color 4), so its stat is census-visible; the spec pastes it
-- directly and never touches characterLevel (socketed gem levels are not char-gated).
describe("TestBitterDead", function()
	before_each(function()
		newBuild()
	end)

	local function setup(group, config)
		build.skillsTab:PasteSocketGroup(group)
		build.mainSocketGroup = 1
		for var, val in pairs(config or { }) do
			build.configTab.input[var] = val
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("consumes up to N cores and adds (N-1) x 100% MORE Damage", function()
		local output, env = setup("Bitter Dead 7/0  1", {
			useApproximations = true, approxKillsPerSecond = 100, approxCorpseLifetime = 4,
		})
		assert.True(env.player.modDB:Flag(nil, "Condition:UseApproximations"))
		-- L7 consumes 3 cores; kills/s supply is ample so all 3 are consumed.
		assert.are.equals(3, output.BitterDeadCorpsesConsumed)
		local ms = env.player.mainSkill
		-- (3 - 1) x 100 = 200% MORE Damage on the skill's own mod list.
		assert.are.equals(200, ms.skillModList:Sum("MORE", ms.skillCfg, "Damage"))
		-- The multiplier is tagged for the GUI approximation label.
		local found = false
		for _, m in ipairs(ms.skillModList:Tabulate("MORE", ms.skillCfg, "Damage")) do
			if m.mod.source == "Bitter Dead (approx.)" then found = true end
		end
		assert.True(found)
	end)

	it("scales the consumed count with gem level", function()
		local output, env = setup("Bitter Dead 4/0  1", {
			useApproximations = true, approxKillsPerSecond = 100, approxCorpseLifetime = 4,
		})
		-- L4 consumes 2 cores -> (2 - 1) x 100 = 100% MORE.
		assert.are.equals(2, output.BitterDeadCorpsesConsumed)
		local ms = env.player.mainSkill
		assert.are.equals(100, ms.skillModList:Sum("MORE", ms.skillCfg, "Damage"))
	end)

	it("is supply-limited below one core and takes no damage penalty", function()
		local output, env = setup("Bitter Dead 7/0  1", {
			useApproximations = true, approxKillsPerSecond = 0.5, approxCorpseLifetime = 4,
		})
		-- 0.5 kills/s / 1.3333 casts/s = 0.375 cores per use < 1 -> the gate holds.
		assert.True(math.abs(output.BitterDeadCorpsesConsumed - 0.375) < 1e-9,
			"consumed: " .. tostring(output.BitterDeadCorpsesConsumed))
		local ms = env.player.mainSkill
		assert.are.equals(0, ms.skillModList:Sum("MORE", ms.skillCfg, "Damage"))
	end)

	it("is zero when the approximations are off", function()
		local output = setup("Bitter Dead 7/0  1", { useApproximations = false })
		assert.is_nil(output.BitterDeadCorpsesConsumed)
	end)
end)