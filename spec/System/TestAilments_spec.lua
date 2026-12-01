describe("TestAilments", function()
	before_each(function()
		newBuild()
	end)

	teardown(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	it("shocked-ground unique applies its magnitude when the enemy is on Shocked Ground", function()
		-- the unique parses to ShockBase 20; only the OnShockedGround config gates it
		local customMods = "Drop Shocked Ground while moving, lasting 8 seconds"

		build.configTab.input.customMods = customMods
		build.configTab.input.conditionEnemyOnShockedGround = true
		build.configTab:BuildModList()
		runCallback("OnFrame")

		assert.are.equals(20, build.calcsTab.mainOutput.CurrentShock)

		newBuild()
		build.configTab.input.customMods = customMods
		build.configTab.input.conditionEnemyOnShockedGround = false
		build.configTab:BuildModList()
		runCallback("OnFrame")

		assert.are.equals(0, build.calcsTab.mainOutput.CurrentShock)
	end)

	--TODO: Bleed is buffed by bleed chance

	it("does not double count chaos damage taken for chaos poison", function()
		build.skillsTab:PasteSocketGroup("Chaos Bolt 1/0  1\nPoison I 1/0  1\n")
		runCallback("OnFrame")

		local baseEffMult = build.calcsTab.mainOutput.PoisonEffMult
		assert.True(baseEffMult and baseEffMult > 0)

		build.configTab.input.customMods = "Nearby enemies take 10% increased Chaos Damage"
		build.configTab:BuildModList()
		runCallback("OnFrame")

		assert.are.equals(1.1, build.calcsTab.mainOutput.PoisonEffMult)
	end)
end)
