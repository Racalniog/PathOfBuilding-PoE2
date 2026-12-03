describe("TestEnergyGenerated", function()
	before_each(function()
		newBuild()
	end)

	it("active_skill_energy_generated_+%_final applies through the skill stat map", function()
		build.skillsTab:PasteSocketGroup("Flame Wall 20/0  1")
		build.buildFlag = true
		runCallback("OnFrame")

		local found
		for _, activeSkill in ipairs(build.calcsTab.calcsEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "FlameWallPlayer" then
				found = activeSkill
			end
		end
		assert.is_not_nil(found)
		-- Flame Wall: active_skill_energy_generated_+%_final = -50 (from constantStats)
		assert.are.same(-50, found.skillModList:Sum("INC", nil, "EnergyGenerated"))
	end)

	it("a Flame Wall build stays computable end-to-end (the wiring is inert but safe)", function()
		build.skillsTab:PasteSocketGroup("Flame Wall 20/0  1")
		build.buildFlag = true
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		assert.is_not_nil(output)
		-- Flame Wall carries active_skill_energy_generated_+%_final = -50, but the
		-- energy wiring's only consumer is the Meta-skill energy path, which no
		-- Flame Wall can reach; the stat is map-only and must not corrupt the calc.
		assert.is_true(output.CombinedDPS ~= nil and output.CombinedDPS > 0)
	end)
end)
