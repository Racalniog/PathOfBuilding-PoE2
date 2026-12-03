describe("TestEnergyGenerated", function()
	before_each(function()
		newBuild()
	end)

	it("active_skill_energy_generated_+%_final is intentionally unmapped (inert — no non-Meta consumer)", function()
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
		-- Flame Wall: active_skill_energy_generated_+%_final = -50 (from constantStats).
		-- Reverted 2026-12-03 (ef89d2527): the stat is NOT wired to EnergyGenerated because
		-- the only EnergyGenerated consumer is the Meta-skill energy path (CalcTriggers.lua,
		-- metaEnergyTrigger), which no Flame Wall can reach. Mapping it anyway would present
		-- "+50% energy generated" on builds that get nothing. Unmapped, the stat stays visible
		-- in the optimizer coverage report as "not calculated".
		assert.are.same(0, found.skillModList:Sum("INC", nil, "EnergyGenerated"))
	end)

	it("a Flame Wall build stays computable end-to-end", function()
		build.skillsTab:PasteSocketGroup("Flame Wall 20/0  1")
		build.buildFlag = true
		runCallback("OnFrame")

		local output = build.calcsTab.mainOutput
		assert.is_not_nil(output)
		-- No inert wiring at all now: unmapped constantStats must not corrupt the calc.
		assert.is_true(output.CombinedDPS ~= nil and output.CombinedDPS > 0)
	end)
end)
