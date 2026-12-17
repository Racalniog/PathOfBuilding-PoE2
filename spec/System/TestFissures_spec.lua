-- Fissure count channel + lingering/aftershock DPS term (1.0.0 [NEEDS OFFICIAL CONFIRMATION]).
-- Count/cap/branch stats resolve from gem constantStats via the SkillStatMap fissure block; the
-- output term (CalcOffence, gated on SkillType.CreatesFissure) is driven by the FissureDamageShare
-- config (default 0 = excluded). See docs/archive/calculationGapsPlan.md window D7 + D12 addendum 2.
describe("TestFissures", function()
	before_each(function()
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
	end)

	local function setupFissure(share)
		build.skillsTab:PasteSocketGroup("Volcanic Fissure 20/0  1\n")
		build.configTab.input.multiplierFissureDamageShare = share
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("resolves the fissure count from gem data (Volcanic Fissure: 2 branching, cap 8)", function()
		local output = setupFissure(0)
		-- Volcanic Fissure constantStats: number_of_branching_fissures 2, no base_number_of_fissures.
		assert.are.equals(2, output.FissureCount)
	end)

	it("emits no fissure DPS while the damage share is 0 (default, excluded)", function()
		local output = setupFissure(0)
		assert.is_nil(output.FissureDPS)
	end)

	it("emits fissure DPS scaled by the configured share when set", function()
		local hundred = setupFissure(100)
		assert.is_true(hundred.FissureDPS and hundred.FissureDPS > 0)
		-- 100% share x 2 fissures x branching mult; the count term is 2x a single-fissure build
		local twoHundred = setupFissure(200)
		assert.is_true(math.abs(twoHundred.FissureDPS - 2 * hundred.FissureDPS) < 0.01)
	end)
end)