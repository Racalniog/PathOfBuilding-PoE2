-- Ward per Remnant (window-15 #2 remnant-family completion).
-- Remnants of Kalguur is a persistent spirit buff carrying SkillType.GeneratesRemnants; its
-- ward_remnants_gain_per_globe stat maps to the WardGainPerRemnant BASE mod, which the
-- CalcOffence GeneratesRemnants block floors (x RemnantEffect) into output.WardGainPerRemnant --
-- the same per-orb channel as life_remnants_gain_per_globe / mana_remnants_mana_gain_per_globe.
-- The spawn-chance / cooldown / duration stats are event rates with no PoB consumer and are
-- NoCalc'd (see SkillStatNoCalc.lua). See docs/archive/calculationGapsPlan.md (window-15 #2).
describe("TestRemnantsWard", function()
	before_each(function()
		newBuild()
	end)

	local function setup(socketed)
		if socketed ~= false then
			build.skillsTab:PasteSocketGroup("Remnants of Kalguur 20/0  1")
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("emits Ward per Remnant from the Remnants of Kalguur buff", function()
		local output = setup()
		assert.is_true(output.WardGainPerRemnant and output.WardGainPerRemnant > 0,
			"expected WardGainPerRemnant > 0, got " .. tostring(output.WardGainPerRemnant))
	end)

	it("emits no Ward per Remnant without the buff socketed", function()
		local output = setup(false)
		assert.is_true(output.WardGainPerRemnant == nil or output.WardGainPerRemnant == 0)
	end)
end)