-- Essence Harvest minion-death mana recoup (D-014 inc 18.6). The support gem (requireSkillTypes
-- Minion + Persistent) makes its supported persistent minions Recoup a % of maximum Mana when one
-- dies. The death rate is the house approxMinionDeathsPerSecond (shared with the other
-- on-minion-death mechanics); the recovery is flattened to a steady rate = recoup% x max Mana x
-- deaths/sec and written as a plain ManaRecovery BASE mod. Max Mana is read from the first pass
-- (env.approxPrev.Mana), so the term only exists once the second pass runs.
describe("TestEssenceHarvest", function()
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

	it("recoups mana on minion death, scaled by the configured death rate", function()
		local output, env = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nEssence Harvest 1/0 1\n", {
			useApproximations = true, approxMinionDeathsPerSecond = 2,
		})
		assert.True(env.player.modDB:Flag(nil, "Condition:UseApproximations"))
		-- The recoup stat lands on the supported minion skill via the support gem.
		local ms = env.player.mainSkill
		assert.are.equals(8, ms.skillModList:Sum("BASE", ms.skillCfg, "RecoupManaOnMinionDeath"))
		-- 8% of 50 max Mana x 2 deaths/s = 8 mana/s.
		assert.True(math.abs(8 - output.EssenceHarvestManaRecovery) < 1e-6,
			"recovery: " .. tostring(output.EssenceHarvestManaRecovery))
		-- The recovery lands as a plain ManaRecovery mod so the recovery channel counts it.
		local found
		for _, m in ipairs(env.player.modDB:Tabulate("BASE", nil, "ManaRecovery")) do
			if m.mod.source == "Essence Harvest (approx.)" then found = m end
		end
		assert.is_not_nil(found)
		assert.True(math.abs(found.mod.value - output.EssenceHarvestManaRecovery) < 1e-6)
	end)

	it("scales linearly with the configured minion death rate", function()
		local output = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nEssence Harvest 1/0 1\n", {
			useApproximations = true, approxMinionDeathsPerSecond = 5,
		})
		-- 8% of 50 max Mana x 5 deaths/s = 20 mana/s.
		assert.True(math.abs(20 - output.EssenceHarvestManaRecovery) < 1e-6,
			"recovery: " .. tostring(output.EssenceHarvestManaRecovery))
	end)

	it("is nil when the approximations are off", function()
		local output = setup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0 1\nEssence Harvest 1/0 1\n", {
			useApproximations = false,
		})
		assert.is_nil(output.EssenceHarvestManaRecovery)
	end)
end)