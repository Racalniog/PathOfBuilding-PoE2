describe("TestGroundEffectDuration", function()
	before_each(function()
		newBuild()
	end)

	it("Persistent Ground I extends the ground-effect duration by 50%", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Razor Quarterstaff
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Frozen Locus 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- Frozen Locus ground effect: 10.0s base
		local baseline = build.calcsTab.mainOutput.Duration
		assert.is_true(baseline ~= nil and baseline >= 9.9 and baseline <= 10.4)

		newBuild()

		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Razor Quarterstaff
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Frozen Locus 20/0  1\nPersistent Ground I 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- +50% support: 10.0s x 1.5 = 15.0s
		local boosted = build.calcsTab.mainOutput.Duration
		assert.is_true(boosted >= 14.7 and boosted <= 15.5, "duration="..tostring(boosted))
	end)

	it("Persistent Ground III covers the same 50% via the shared mapping", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Razor Quarterstaff
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Frozen Locus 20/0  1\nPersistent Ground III 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- same +50% as Persistent Ground I -> 10.0s x 1.5 = 15.0s
		local boosted = build.calcsTab.mainOutput.Duration
		assert.is_true(boosted >= 14.7 and boosted <= 15.5, "duration="..tostring(boosted))
	end)
end)
