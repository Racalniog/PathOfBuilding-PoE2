-- Glory generation from the item-12 cheap-win sweep (2026-12-08): Heavy Stun (HammerOfTheGods, via the
-- HeavyStunBuildupAvg declared-event approximation), Ward spent (Skyfall) and Life spent (Zerphi's Infamy, via
-- output.WardPerSecondCost / output.LifePerSecondCost). All feed the shared "Glory/s" display
-- (calcs.spearOfSolarisGlory / calcs.resourceSpentGlory, CalcTriggers.lua).
describe("TestGloryGeneration", function()
	before_each(function()
		newBuild()
	end)

	local function recalculate()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	it("builds Glory per Heavy Stun for Hammer of the Gods", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Hammer of the Gods 1/0  1")
		recalculate()
		local output = build.calcsTab.mainOutput
		assert.is_true((output.HeavyStunBuildupAvg or 0) > 0, "the skill should build stun buildup")
		assert.is_true((output.GloryGenerationRate or 0) > 0, "Glory/s from Heavy Stuns should be positive")
		local lines = build.calcsTab.mainEnv.player.breakdown.GloryGenerationRate
		assert.is_not_nil(lines)
		local found = false
		for _, line in ipairs(lines) do
			if line:find("Heavy Stun") then found = true end
		end
		assert.is_true(found, "the breakdown should show the Heavy Stun rate")
	end)

	it("builds Glory from the Runic Ward Skyfall spends", function()
		build.skillsTab:PasteSocketGroup("Skyfall 1/0  1")
		recalculate()
		local output = build.calcsTab.mainOutput
		assert.is_true((output.WardPerSecondCost or 0) > 0, "Skyfall should spend Runic Ward per second")
		assert.is_true((output.GloryGenerationRate or 0) > 0, "Glory/s from the Ward spent should be positive")
		local lines = build.calcsTab.mainEnv.player.breakdown.GloryGenerationRate
		assert.is_not_nil(lines)
		local found = false
		for _, line in ipairs(lines) do
			if line:find("Runic Ward spent per second") then found = true end
		end
		assert.is_true(found, "the breakdown should show the Ward conversion")
	end)

	it("builds Glory from the Life a Zerphi-supported skill spends", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nRazor Quarterstaff\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Falling Thunder 1/0  1\nZerphi's Infamy 1/0  1\n")
		build.configTab.input.customMods = "Skill Mana Costs Converted to Life Costs\n"
		build.configTab:BuildModList()
		recalculate()
		local output = build.calcsTab.mainOutput
		assert.is_true((output.LifePerSecondCost or 0) > 0, "the converted Life cost should produce a Life cost rate")
		assert.is_true((output.GloryGenerationRate or 0) > 0, "Glory/s from the Life spent should be positive")
		local lines = build.calcsTab.mainEnv.player.breakdown.GloryGenerationRate
		assert.is_not_nil(lines)
		local found = false
		for _, line in ipairs(lines) do
			if line:find("Life spent per second") then found = true end
		end
		assert.is_true(found, "the breakdown should show the Life conversion")
	end)
end)