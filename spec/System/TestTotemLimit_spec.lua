describe("TestTotemLimit", function()
	before_each(function()
		newBuild()
	end)

	it("Cirel's Cultivation caps Ancestral Warrior Totem (non-modifiable 10) to 1", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ancestral Warrior Totem 20/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- baseline: skill's non_modifiable_totem_limit = 10
		assert.are.equals(10, build.calcsTab.mainOutput.TotemsSummoned)

		newBuild()

		build.itemsTab:CreateDisplayItemFromRaw([[
New Item
Wooden Club
]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Ancestral Warrior Totem 20/0  1\nCirel's Cultivation 1/0  1\n")
		build.configTab:BuildModList()
		runCallback("OnFrame")

		-- support: number_of_totems_allowed_is_1 -> ActiveTotemLimit OVERRIDE 1
		assert.are.equals(1, build.calcsTab.mainOutput.TotemsSummoned)
	end)
end)
